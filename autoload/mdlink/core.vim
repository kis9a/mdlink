scriptencoding utf-8
" mdlink/core.vim - Core logic for mdlink
" Maintainer: kis9a
" License: MIT

let s:save_cpo = &cpoptions
set cpoptions&vim

function! mdlink#core#isValidLink(link) abort
  if a:link =~? '^https\?://\S\+$'
    return a:link
  else
    return v:null
  endif
endfunction

" Extract URL at cursor using regex (more robust than <cfile>)
" Returns: {'url': string, 'start': number, 'end': number} or v:null
" Note: 'start' is 1-based, 'end' is 0-based exclusive (matchstrpos format)
function! mdlink#core#extractUrlAtCursor() abort
  let line = getline('.')
  let col = col('.')

  let url_pattern = '\chttps\?://[^[:space:]]\+'

  let pos = 0
  while 1
    let match_result = matchstrpos(line, url_pattern, pos)
    let matched_url = match_result[0]
    let start_pos_0based = match_result[1]
    let end_pos_0based = match_result[2]
    let original_end = end_pos_0based

    if start_pos_0based == -1
      break
    endif

    " Trim trailing punctuation (common in Markdown: "https://example.com.")
    let trimmed_url = matched_url
    let trimmed_end = end_pos_0based

    " Handle balanced brackets in URLs (e.g., Wikipedia links)
    let open_parens = len(substitute(trimmed_url, '[^(]', '', 'g'))
    let close_parens = len(substitute(trimmed_url, '[^)]', '', 'g'))
    let open_brackets = len(substitute(trimmed_url, '[^\[]', '', 'g'))
    let close_brackets = len(substitute(trimmed_url, '[^\]]', '', 'g'))

    while trimmed_url =~# '[.,:;!?>''"]$'
      let trimmed_url = trimmed_url[:-2]
      let trimmed_end -= 1
    endwhile

    " Only trim closing brackets if unbalanced (likely Markdown syntax)
    while trimmed_url =~# ')$' && close_parens > open_parens
      let trimmed_url = trimmed_url[:-2]
      let trimmed_end -= 1
      let close_parens -= 1
    endwhile

    while trimmed_url =~# '\]$' && close_brackets > open_brackets
      let trimmed_url = trimmed_url[:-2]
      let trimmed_end -= 1
      let close_brackets -= 1
    endwhile

    " Advance pos to avoid infinite loop
    let pos = original_end

    if empty(trimmed_url)
      continue
    endif

    let start_col = start_pos_0based + 1
    let end_col = trimmed_end

    if col >= start_col && col <= end_col
      return {'url': trimmed_url, 'start': start_col, 'end': end_col}
    endif
  endwhile

  return v:null
endfunction

function! mdlink#core#decodeHtmlEntity(text) abort
  let result = a:text
  let result = substitute(result, '&amp;', '\&', 'g')
  let result = substitute(result, '&lt;', '<', 'g')
  let result = substitute(result, '&gt;', '>', 'g')
  let result = substitute(result, '&quot;', '"', 'g')
  let result = substitute(result, '&#39;', "'", 'g')
  let result = substitute(result, '&nbsp;', ' ', 'g')

  while 1
    let match = matchlist(result, '&#\(\d\+\);')
    if empty(match)
      break
    endif
    let codepoint = str2nr(match[1])
    let char = nr2char(codepoint)
    let result = substitute(result, '&#' . match[1] . ';', char, '')
  endwhile

  while 1
    let match = matchlist(result, '\c&#x\(\x\+\);')
    if empty(match)
      break
    endif
    let codepoint = str2nr(match[1], 16)
    let char = nr2char(codepoint)
    let result = substitute(result, '\c&#x' . match[1] . ';', char, '')
  endwhile

  return result
endfunction

function! mdlink#core#extractTitleFromHtml(html) abort
  if a:html ==# ''
    return v:null
  endif

  " Prioritize <head> to avoid SVG titles
  let target = a:html
  let head_match = matchstr(a:html, '\c<head\%(\s\+[^>]*\)\?>\_.\{-}</head>')
  if head_match !=# ''
    let target = head_match
  endif

  let title_pattern = '\c<title\%(\s\+[^>]*\)\?>\s*\(\_.\{-}\)\s*</title>'
  let last_title = v:null
  let pos = 0

  while 1
    let match_result = matchstrpos(target, title_pattern, pos)
    let matched_str = match_result[0]
    let start_pos = match_result[1]
    let end_pos = match_result[2]

    if start_pos == -1
      break
    endif

    let content = matchstr(matched_str, '\c<title\%(\s\+[^>]*\)\?>\s*\zs\_.\{-}\ze\s*</title>')
    let content = substitute(content, '<[^>]*>', '', 'g')
    let content = mdlink#core#decodeHtmlEntity(content)
    let content = substitute(content, '\_s\+', ' ', 'g')
    let content = trim(content)

    if content !=# ''
      let last_title = content
    endif

    let pos = end_pos
  endwhile

  return last_title
endfunction

function! mdlink#core#escapeMdTitle(title) abort
  let escaped = a:title
  " Escape backslashes first to prevent double-escaping
  let escaped = substitute(escaped, '\\', '\\\\', 'g')
  " Escape brackets that would break Markdown link syntax
  let escaped = substitute(escaped, '\[', '\\[', 'g')
  let escaped = substitute(escaped, '\]', '\\]', 'g')
  return escaped
endfunction

function! mdlink#core#makeMdLink(title, link) abort
  let safe_title = mdlink#core#escapeMdTitle(a:title)
  return '['. safe_title .']('. a:link .')'
endfunction

function! mdlink#core#insertMdLink(link) abort
  let line = getline('.')
  let column = col('.')
  let before = column > 1 ? line[:column - 2] : ''
  let after = line[column - 1:]
  let newLine = before . a:link . after
  call setline('.', newLine)
endfunction

function! mdlink#core#replaceCursorLink(url_info, mdlink) abort
  let line = getline('.')
  let start = a:url_info.start
  let end_pos = a:url_info.end
  let before = start > 1 ? line[: start - 2] : ''
  let after = line[end_pos : ]
  let newLine = before . a:mdlink . after
  call setline('.', newLine)
endfunction

let &cpoptions = s:save_cpo
unlet s:save_cpo
