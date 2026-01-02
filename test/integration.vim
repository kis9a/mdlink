scriptencoding utf-8

let s:suite = themis#suite('integration')
let s:assert = themis#helper('assert')

function! s:suite.before_each() abort
  enew
  unlet! g:loaded_mdlink
  execute 'source plugin/mdlink.vim'
endfunction

function! s:suite.after_each() abort
  bwipeout!
endfunction

function! s:set_line_and_cursor(line_text, col) abort
  call setline(1, a:line_text)
  call cursor(1, a:col)
endfunction

" Test 1: Replace URL with markdown link (basic)
function! s:suite.test_replace_basic_url() abort
  call s:set_line_and_cursor('Check https://example.com for info', 15)
  let url_info = mdlink#core#extractUrlAtCursor()
  call s:assert.not_equal(url_info, v:null)

  let mdlink = mdlink#core#makeMdLink('Example Domain', url_info.url)
  call mdlink#core#replaceCursorLink(url_info, mdlink)

  call s:assert.equal(getline(1), 'Check [Example Domain](https://example.com) for info')
endfunction

" Test 2: Replace URL at beginning of line
function! s:suite.test_replace_url_at_start() abort
  call s:set_line_and_cursor('https://example.com is great', 10)
  let url_info = mdlink#core#extractUrlAtCursor()
  call s:assert.not_equal(url_info, v:null)

  let mdlink = mdlink#core#makeMdLink('Example', url_info.url)
  call mdlink#core#replaceCursorLink(url_info, mdlink)

  call s:assert.equal(getline(1), '[Example](https://example.com) is great')
endfunction

" Test 3: Replace URL at end of line
function! s:suite.test_replace_url_at_end() abort
  call s:set_line_and_cursor('Visit https://example.com', 20)
  let url_info = mdlink#core#extractUrlAtCursor()
  call s:assert.not_equal(url_info, v:null)

  let mdlink = mdlink#core#makeMdLink('Example', url_info.url)
  call mdlink#core#replaceCursorLink(url_info, mdlink)

  call s:assert.equal(getline(1), 'Visit [Example](https://example.com)')
endfunction

" Test 4: Replace URL with special characters in title
function! s:suite.test_replace_with_special_title() abort
  call s:set_line_and_cursor('https://example.com', 10)
  let url_info = mdlink#core#extractUrlAtCursor()
  call s:assert.not_equal(url_info, v:null)

  let mdlink = mdlink#core#makeMdLink('Site [2024]', url_info.url)
  call mdlink#core#replaceCursorLink(url_info, mdlink)

  call s:assert.equal(getline(1), '[Site \[2024\]](https://example.com)')
endfunction

" Test 5: Insert link at cursor
function! s:suite.test_insert_at_cursor() abort
  call s:set_line_and_cursor('Text here', 5)
  let mdlink = mdlink#core#makeMdLink('Link', 'https://example.com')
  call mdlink#core#insertMdLink(mdlink)

  call s:assert.equal(getline(1), 'Text[Link](https://example.com) here')
endfunction

" Test 6: Insert link at beginning (col 1)
function! s:suite.test_insert_at_col_1() abort
  call s:set_line_and_cursor('Text', 1)
  let mdlink = mdlink#core#makeMdLink('Link', 'https://example.com')
  call mdlink#core#insertMdLink(mdlink)

  call s:assert.equal(getline(1), '[Link](https://example.com)Text')
endfunction

" Test 7: Insert link at specific position
function! s:suite.test_insert_at_position() abort
  call s:set_line_and_cursor('Text', 4)
  let mdlink = mdlink#core#makeMdLink('Link', 'https://example.com')
  call mdlink#core#insertMdLink(mdlink)

  call s:assert.equal(getline(1), 'Tex[Link](https://example.com)t')
endfunction

" Test 8: Extract and replace URL with trailing period
function! s:suite.test_extract_replace_trailing_period() abort
  call s:set_line_and_cursor('See https://example.com.', 15)
  let url_info = mdlink#core#extractUrlAtCursor()
  call s:assert.not_equal(url_info, v:null)
  call s:assert.equal(url_info.url, 'https://example.com')

  let mdlink = mdlink#core#makeMdLink('Site', url_info.url)
  call mdlink#core#replaceCursorLink(url_info, mdlink)

  call s:assert.equal(getline(1), 'See [Site](https://example.com).')
endfunction

" Test 9: Extract and replace URL in parentheses
function! s:suite.test_extract_replace_in_parens() abort
  call s:set_line_and_cursor('Link (https://example.com)', 15)
  let url_info = mdlink#core#extractUrlAtCursor()
  call s:assert.not_equal(url_info, v:null)
  call s:assert.equal(url_info.url, 'https://example.com')

  let mdlink = mdlink#core#makeMdLink('Site', url_info.url)
  call mdlink#core#replaceCursorLink(url_info, mdlink)

  call s:assert.equal(getline(1), 'Link ([Site](https://example.com))')
endfunction

" Test 10: Extract and replace Wikipedia URL with balanced parens
function! s:suite.test_extract_replace_wikipedia() abort
  call s:set_line_and_cursor('https://en.wikipedia.org/wiki/A_(B)', 20)
  let url_info = mdlink#core#extractUrlAtCursor()
  call s:assert.not_equal(url_info, v:null)
  call s:assert.equal(url_info.url, 'https://en.wikipedia.org/wiki/A_(B)')

  let mdlink = mdlink#core#makeMdLink('Article A', url_info.url)
  call mdlink#core#replaceCursorLink(url_info, mdlink)

  call s:assert.equal(getline(1), '[Article A](https://en.wikipedia.org/wiki/A_(B))')
endfunction

" Test 11: Full workflow - extract title from HTML
function! s:suite.test_full_workflow_html_title() abort
  let html = '<html><head><title>Example Domain</title></head></html>'
  let title = mdlink#core#extractTitleFromHtml(html)
  call s:assert.equal(title, 'Example Domain')

  call s:set_line_and_cursor('https://example.com', 10)
  let url_info = mdlink#core#extractUrlAtCursor()
  call s:assert.not_equal(url_info, v:null)

  let mdlink = mdlink#core#makeMdLink(title, url_info.url)
  call mdlink#core#replaceCursorLink(url_info, mdlink)

  call s:assert.equal(getline(1), '[Example Domain](https://example.com)')
endfunction

" Test 12: Full workflow with HTML entities in title
function! s:suite.test_full_workflow_with_entities() abort
  let html = '<title>Tom &amp; Jerry</title>'
  let title = mdlink#core#extractTitleFromHtml(html)
  call s:assert.equal(title, 'Tom & Jerry')

  call s:set_line_and_cursor('https://example.com', 10)
  let url_info = mdlink#core#extractUrlAtCursor()

  let mdlink = mdlink#core#makeMdLink(title, url_info.url)
  call mdlink#core#replaceCursorLink(url_info, mdlink)

  call s:assert.equal(getline(1), '[Tom & Jerry](https://example.com)')
endfunction

" Test 13: Full workflow with brackets in title
function! s:suite.test_full_workflow_with_brackets() abort
  let html = '<title>Site [2024 Edition]</title>'
  let title = mdlink#core#extractTitleFromHtml(html)
  call s:assert.equal(title, 'Site [2024 Edition]')

  call s:set_line_and_cursor('https://example.com', 10)
  let url_info = mdlink#core#extractUrlAtCursor()

  let mdlink = mdlink#core#makeMdLink(title, url_info.url)
  call mdlink#core#replaceCursorLink(url_info, mdlink)

  call s:assert.equal(getline(1), '[Site \[2024 Edition\]](https://example.com)')
endfunction

" Test 14: Multiple URLs on same line - replace first
function! s:suite.test_multiple_urls_replace_first() abort
  call s:set_line_and_cursor('https://first.com and https://second.com', 10)
  let url_info = mdlink#core#extractUrlAtCursor()
  call s:assert.equal(url_info.url, 'https://first.com')

  let mdlink = mdlink#core#makeMdLink('First', url_info.url)
  call mdlink#core#replaceCursorLink(url_info, mdlink)

  call s:assert.equal(getline(1), '[First](https://first.com) and https://second.com')
endfunction

" Test 15: Multiple URLs on same line - replace second
function! s:suite.test_multiple_urls_replace_second() abort
  call s:set_line_and_cursor('https://first.com and https://second.com', 30)
  let url_info = mdlink#core#extractUrlAtCursor()
  call s:assert.equal(url_info.url, 'https://second.com')

  let mdlink = mdlink#core#makeMdLink('Second', url_info.url)
  call mdlink#core#replaceCursorLink(url_info, mdlink)

  call s:assert.equal(getline(1), 'https://first.com and [Second](https://second.com)')
endfunction

" Test 16: Replace URL with query parameters
function! s:suite.test_replace_url_with_query() abort
  call s:set_line_and_cursor('https://example.com?q=vim&lang=en', 20)
  let url_info = mdlink#core#extractUrlAtCursor()
  call s:assert.not_equal(url_info, v:null)
  call s:assert.equal(url_info.url, 'https://example.com?q=vim&lang=en')

  let mdlink = mdlink#core#makeMdLink('Search', url_info.url)
  call mdlink#core#replaceCursorLink(url_info, mdlink)

  call s:assert.equal(getline(1), '[Search](https://example.com?q=vim&lang=en)')
endfunction

" Test 17: isValidLink integration
function! s:suite.test_validate_before_use() abort
  let url = 'https://example.com'
  call s:assert.not_equal(mdlink#core#isValidLink(url), v:null)

  call s:set_line_and_cursor(url, 10)
  let url_info = mdlink#core#extractUrlAtCursor()
  call s:assert.not_equal(url_info, v:null)

  " Validate extracted URL
  call s:assert.not_equal(mdlink#core#isValidLink(url_info.url), v:null)
endfunction

" Test 18: Empty line handling
function! s:suite.test_empty_line_handling() abort
  call s:set_line_and_cursor('', 1)
  let url_info = mdlink#core#extractUrlAtCursor()
  call s:assert.equal(url_info, v:null)
endfunction

" Test 19: Insert on empty line
function! s:suite.test_insert_on_empty_line() abort
  call s:set_line_and_cursor('', 1)
  let mdlink = mdlink#core#makeMdLink('Link', 'https://example.com')
  call mdlink#core#insertMdLink(mdlink)

  call s:assert.equal(getline(1), '[Link](https://example.com)')
endfunction

" Test 20: Complex real-world scenario
function! s:suite.test_complex_real_world() abort
  let html = '<title>GitHub - vim/vim: The official repository</title>'
  let title = mdlink#core#extractTitleFromHtml(html)
  call s:assert.equal(title, 'GitHub - vim/vim: The official repository')

  call s:set_line_and_cursor('See https://github.com/vim/vim for details.', 20)
  let url_info = mdlink#core#extractUrlAtCursor()
  call s:assert.equal(url_info.url, 'https://github.com/vim/vim')

  let mdlink = mdlink#core#makeMdLink(title, url_info.url)
  call mdlink#core#replaceCursorLink(url_info, mdlink)

  call s:assert.equal(getline(1), 'See [GitHub - vim/vim: The official repository](https://github.com/vim/vim) for details.')
endfunction

" Test 21: URL with fragment
function! s:suite.test_url_with_fragment() abort
  call s:set_line_and_cursor('https://example.com/page#section', 20)
  let url_info = mdlink#core#extractUrlAtCursor()
  call s:assert.equal(url_info.url, 'https://example.com/page#section')

  let mdlink = mdlink#core#makeMdLink('Section', url_info.url)
  call mdlink#core#replaceCursorLink(url_info, mdlink)

  call s:assert.equal(getline(1), '[Section](https://example.com/page#section)')
endfunction

" Test 22: Localhost URL
function! s:suite.test_localhost_url() abort
  call s:set_line_and_cursor('http://localhost:3000/api/users', 20)
  let url_info = mdlink#core#extractUrlAtCursor()
  call s:assert.equal(url_info.url, 'http://localhost:3000/api/users')

  " Validate it
  call s:assert.not_equal(mdlink#core#isValidLink(url_info.url), v:null)

  let mdlink = mdlink#core#makeMdLink('API', url_info.url)
  call mdlink#core#replaceCursorLink(url_info, mdlink)

  call s:assert.equal(getline(1), '[API](http://localhost:3000/api/users)')
endfunction

function! s:suite.test_title_with_emoji() abort
  let html = '<title>Hello 😀 World</title>'
  let title = mdlink#core#extractTitleFromHtml(html)
  call s:assert.equal(title, 'Hello 😀 World')

  call s:set_line_and_cursor('https://example.com', 10)
  let url_info = mdlink#core#extractUrlAtCursor()

  let mdlink = mdlink#core#makeMdLink(title, url_info.url)
  call mdlink#core#replaceCursorLink(url_info, mdlink)

  call s:assert.equal(getline(1), '[Hello 😀 World](https://example.com)')
endfunction

function! s:suite.test_replace_preserves_surrounding() abort
  call s:set_line_and_cursor('Before https://example.com after', 20)
  let url_info = mdlink#core#extractUrlAtCursor()

  let mdlink = mdlink#core#makeMdLink('Link', url_info.url)
  call mdlink#core#replaceCursorLink(url_info, mdlink)

  call s:assert.equal(getline(1), 'Before [Link](https://example.com) after')
endfunction

function! s:suite.test_multiple_trailing_punct() abort
  call s:set_line_and_cursor('Visit https://example.com...', 20)
  let url_info = mdlink#core#extractUrlAtCursor()
  call s:assert.equal(url_info.url, 'https://example.com')

  let mdlink = mdlink#core#makeMdLink('Site', url_info.url)
  call mdlink#core#replaceCursorLink(url_info, mdlink)

  call s:assert.equal(getline(1), 'Visit [Site](https://example.com)...')
endfunction
