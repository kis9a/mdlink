scriptencoding utf-8
" mdlink/command.vim - Command implementations
" Maintainer: kis9a
" License: MIT

let s:save_cpo = &cpoptions
set cpoptions&vim

function! s:promptInput() abort
  let curline = getline('.')
  echohl MdLinkPromptColor
  call inputsave()
  let promptInput=input('Link > ')
  echohl NONE
  call inputrestore()
  call setline('.', curline)
  return promptInput
endfunction

function! s:mdLinkInputCallback(html, context) abort
  if a:context.bufnr != bufnr('%')
    redraw
    echohl WarningMsg
    echo 'Switched buffers, skipping insertion'
    echohl NONE
    return
  endif

  if a:context.changedtick != b:changedtick
    redraw
    echohl WarningMsg
    echo 'Buffer was modified, skipping insertion'
    echohl NONE
    return
  endif

  if a:html ==# ''
    return
  endif

  let title = mdlink#core#extractTitleFromHtml(a:html)
  if title is v:null
    redraw
    echohl WarningMsg
    echo 'Failed to extract title from: ' . a:context.link
    echohl NONE
    return
  endif

  let mdlink = mdlink#core#makeMdLink(title, a:context.link)

  call setpos('.', a:context.cursor_pos)
  call mdlink#core#insertMdLink(mdlink)

  redraw
  echo 'Inserted: [' . title . ']'
endfunction

function! mdlink#command#input() abort
  let link = s:promptInput()
  if link ==# ''
    return
  endif
  if mdlink#core#isValidLink(link) is v:null
    echohl WarningMsg
    echo 'Invalid link input'
    echohl NONE
    return v:null
  endif

  if g:mdlink_async && mdlink#compat#hasAsyncJob()
    let context = {
      \ 'link': link,
      \ 'cursor_pos': getpos('.'),
      \ 'changedtick': b:changedtick,
      \ 'bufnr': bufnr('%')
      \ }
    call mdlink#deps#http#fetchAsync(link, function('s:mdLinkInputCallback'), context)
  else
    let html = mdlink#deps#http#fetchSync(link)
    if html ==# ''
      return v:null
    endif
    let title = mdlink#core#extractTitleFromHtml(html)
    if title is v:null
      echohl WarningMsg
      echo 'Failed to extract title from: ' . link
      echohl NONE
      return v:null
    endif
    call mdlink#core#insertMdLink(mdlink#core#makeMdLink(title, link))
    redraw
    echo 'Inserted: [' . title . ']'
  endif
endfunction

function! s:mdLinkReplaceCallback(html, context) abort
  if a:context.bufnr != bufnr('%')
    redraw
    echohl WarningMsg
    echo 'Switched buffers, skipping replacement'
    echohl NONE
    return
  endif

  if a:context.changedtick != b:changedtick
    redraw
    echohl WarningMsg
    echo 'Buffer was modified, skipping replacement'
    echohl NONE
    return
  endif

  if a:html ==# ''
    return
  endif

  let title = mdlink#core#extractTitleFromHtml(a:html)
  if title is v:null
    redraw
    echohl WarningMsg
    echo 'Failed to extract title from: ' . a:context.link
    echohl NONE
    return
  endif

  let mdlink = mdlink#core#makeMdLink(title, a:context.link)

  call setpos('.', a:context.cursor_pos)

  let url_info = mdlink#core#extractUrlAtCursor()
  if url_info isnot v:null && url_info.url ==# a:context.link
    call mdlink#core#replaceCursorLink(url_info, mdlink)
    redraw
    echo 'Replaced with: [' . title . ']'
  else
    redraw
    echohl WarningMsg
    echo 'URL at cursor changed or removed'
    echohl NONE
  endif
endfunction

function! mdlink#command#replace() abort
  let url_info = mdlink#core#extractUrlAtCursor()
  if url_info is v:null
    echohl WarningMsg
    echo 'No URL found at cursor position'
    echohl NONE
    return v:null
  endif

  let link = url_info.url
  if mdlink#core#isValidLink(link) is v:null
    echohl WarningMsg
    echo 'Invalid URL format'
    echohl NONE
    return v:null
  endif

  if g:mdlink_async && mdlink#compat#hasAsyncJob()
    let context = {
      \ 'link': link,
      \ 'url_info': url_info,
      \ 'cursor_pos': getpos('.'),
      \ 'changedtick': b:changedtick,
      \ 'bufnr': bufnr('%')
      \ }
    call mdlink#deps#http#fetchAsync(link, function('s:mdLinkReplaceCallback'), context)
  else
    let html = mdlink#deps#http#fetchSync(link)
    if html ==# ''
      return v:null
    endif
    let title = mdlink#core#extractTitleFromHtml(html)
    if title is v:null
      echohl WarningMsg
      echo 'Failed to extract title from: ' . link
      echohl NONE
      return v:null
    endif
    call mdlink#core#replaceCursorLink(url_info, mdlink#core#makeMdLink(title, link))
    redraw
    echo 'Replaced with: [' . title . ']'
  endif
endfunction

let &cpoptions = s:save_cpo
unlet s:save_cpo
