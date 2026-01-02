let s:suite = themis#suite('url_extraction')
let s:assert = themis#helper('assert')


function! s:suite.before_each() abort
  enew
  unlet! g:loaded_mdlink
  execute 'source plugin/mdlink.vim'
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

" Test 1: Basic HTTP URL
function! s:suite.test_basic_http_url() abort
  call s:set_line_and_cursor('http://example.com', 10)
  let result = mdlink#core#extractUrlAtCursor()
  call s:assert.not_equal(result, v:null)
  call s:assert.equal(result.url, 'http://example.com')
endfunction

" Test 2: Basic HTTPS URL
function! s:suite.test_basic_https_url() abort
  call s:set_line_and_cursor('https://example.com', 10)
  let result = mdlink#core#extractUrlAtCursor()
  call s:assert.not_equal(result, v:null)
  call s:assert.equal(result.url, 'https://example.com')
endfunction

" Test 3: URL with path
function! s:suite.test_url_with_path() abort
  call s:set_line_and_cursor('https://example.com/path/to/page', 15)
  let result = mdlink#core#extractUrlAtCursor()
  call s:assert.not_equal(result, v:null)
  call s:assert.equal(result.url, 'https://example.com/path/to/page')
endfunction

" Test 4: URL with query parameters
function! s:suite.test_url_with_query_params() abort
  call s:set_line_and_cursor('https://example.com/search?q=vim&lang=en', 20)
  let result = mdlink#core#extractUrlAtCursor()
  call s:assert.not_equal(result, v:null)
  call s:assert.equal(result.url, 'https://example.com/search?q=vim&lang=en')
endfunction

" Test 5: URL with fragment
function! s:suite.test_url_with_fragment() abort
  call s:set_line_and_cursor('https://example.com/page#section', 15)
  let result = mdlink#core#extractUrlAtCursor()
  call s:assert.not_equal(result, v:null)
  call s:assert.equal(result.url, 'https://example.com/page#section')
endfunction

" Test 6: URL with trailing period (sentence ending)
function! s:suite.test_url_trailing_period() abort
  call s:set_line_and_cursor('See https://example.com.', 15)
  let result = mdlink#core#extractUrlAtCursor()
  call s:assert.not_equal(result, v:null)
  call s:assert.equal(result.url, 'https://example.com')
endfunction

" Test 7: URL with trailing comma
function! s:suite.test_url_trailing_comma() abort
  call s:set_line_and_cursor('Link: https://example.com, another', 15)
  let result = mdlink#core#extractUrlAtCursor()
  call s:assert.not_equal(result, v:null)
  call s:assert.equal(result.url, 'https://example.com')
endfunction

" Test 8: URL with trailing exclamation
function! s:suite.test_url_trailing_exclamation() abort
  call s:set_line_and_cursor('Check https://example.com!', 15)
  let result = mdlink#core#extractUrlAtCursor()
  call s:assert.not_equal(result, v:null)
  call s:assert.equal(result.url, 'https://example.com')
endfunction

" Test 9: URL in parentheses (Markdown style)
function! s:suite.test_url_in_parentheses() abort
  call s:set_line_and_cursor('Link (https://example.com)', 15)
  let result = mdlink#core#extractUrlAtCursor()
  call s:assert.not_equal(result, v:null)
  call s:assert.equal(result.url, 'https://example.com')
endfunction

" Test 10: URL with balanced parentheses (Wikipedia style)
function! s:suite.test_url_balanced_parentheses() abort
  call s:set_line_and_cursor('https://en.wikipedia.org/wiki/Example_(disambiguation)', 30)
  let result = mdlink#core#extractUrlAtCursor()
  call s:assert.not_equal(result, v:null)
  call s:assert.equal(result.url, 'https://en.wikipedia.org/wiki/Example_(disambiguation)')
endfunction

" Test 11: URL with multiple balanced parentheses
function! s:suite.test_url_multiple_balanced_parens() abort
  call s:set_line_and_cursor('https://example.com/path(a(b)c)', 20)
  let result = mdlink#core#extractUrlAtCursor()
  call s:assert.not_equal(result, v:null)
  call s:assert.equal(result.url, 'https://example.com/path(a(b)c)')
endfunction

" Test 12: URL in square brackets
function! s:suite.test_url_in_square_brackets() abort
  call s:set_line_and_cursor('[https://example.com]', 15)
  let result = mdlink#core#extractUrlAtCursor()
  call s:assert.not_equal(result, v:null)
  call s:assert.equal(result.url, 'https://example.com')
endfunction

" Test 13: URL with balanced square brackets
function! s:suite.test_url_balanced_square_brackets() abort
  call s:set_line_and_cursor('https://example.com/path[index]', 20)
  let result = mdlink#core#extractUrlAtCursor()
  call s:assert.not_equal(result, v:null)
  call s:assert.equal(result.url, 'https://example.com/path[index]')
endfunction

" Test 14: URL in double quotes
function! s:suite.test_url_in_quotes() abort
  call s:set_line_and_cursor('"https://example.com"', 15)
  let result = mdlink#core#extractUrlAtCursor()
  call s:assert.not_equal(result, v:null)
  call s:assert.equal(result.url, 'https://example.com')
endfunction

" Test 15: Cursor at URL start
function! s:suite.test_cursor_at_url_start() abort
  call s:set_line_and_cursor('https://example.com', 1)
  let result = mdlink#core#extractUrlAtCursor()
  call s:assert.not_equal(result, v:null)
  call s:assert.equal(result.url, 'https://example.com')
endfunction

" Test 16: Cursor at URL end
function! s:suite.test_cursor_at_url_end() abort
  call s:set_line_and_cursor('https://example.com', 19)
  let result = mdlink#core#extractUrlAtCursor()
  call s:assert.not_equal(result, v:null)
  call s:assert.equal(result.url, 'https://example.com')
endfunction

" Test 17: Cursor before URL
function! s:suite.test_cursor_before_url() abort
  call s:set_line_and_cursor('Text https://example.com', 3)
  let result = mdlink#core#extractUrlAtCursor()
  call s:assert.equal(result, v:null)
endfunction

" Test 18: Cursor after URL
function! s:suite.test_cursor_after_url() abort
  call s:set_line_and_cursor('https://example.com more', 22)
  let result = mdlink#core#extractUrlAtCursor()
  call s:assert.equal(result, v:null)
endfunction

" Test 19: Multiple URLs on same line (cursor on first)
function! s:suite.test_multiple_urls_first() abort
  call s:set_line_and_cursor('https://first.com and https://second.com', 10)
  let result = mdlink#core#extractUrlAtCursor()
  call s:assert.not_equal(result, v:null)
  call s:assert.equal(result.url, 'https://first.com')
endfunction

" Test 20: Multiple URLs on same line (cursor on second)
function! s:suite.test_multiple_urls_second() abort
  call s:set_line_and_cursor('https://first.com and https://second.com', 30)
  let result = mdlink#core#extractUrlAtCursor()
  call s:assert.not_equal(result, v:null)
  call s:assert.equal(result.url, 'https://second.com')
endfunction

" Test 21: URL with port number
function! s:suite.test_url_with_port() abort
  call s:set_line_and_cursor('https://example.com:8080/path', 15)
  let result = mdlink#core#extractUrlAtCursor()
  call s:assert.not_equal(result, v:null)
  call s:assert.equal(result.url, 'https://example.com:8080/path')
endfunction

" Test 22: URL with username
function! s:suite.test_url_with_username() abort
  call s:set_line_and_cursor('https://user@example.com/path', 15)
  let result = mdlink#core#extractUrlAtCursor()
  call s:assert.not_equal(result, v:null)
  call s:assert.equal(result.url, 'https://user@example.com/path')
endfunction

" Test 23: URL with special characters in query
function! s:suite.test_url_special_chars_in_query() abort
  call s:set_line_and_cursor('https://example.com?key=value%20space&other=data', 25)
  let result = mdlink#core#extractUrlAtCursor()
  call s:assert.not_equal(result, v:null)
  call s:assert.equal(result.url, 'https://example.com?key=value%20space&other=data')
endfunction

" Test 24: No URL on line
function! s:suite.test_no_url() abort
  call s:set_line_and_cursor('Just some text without URLs', 10)
  let result = mdlink#core#extractUrlAtCursor()
  call s:assert.equal(result, v:null)
endfunction

" Test 25: Empty line
function! s:suite.test_empty_line() abort
  call s:set_line_and_cursor('', 1)
  let result = mdlink#core#extractUrlAtCursor()
  call s:assert.equal(result, v:null)
endfunction

" Test 26: URL with trailing semicolon
function! s:suite.test_url_trailing_semicolon() abort
  call s:set_line_and_cursor('Link: https://example.com;', 15)
  let result = mdlink#core#extractUrlAtCursor()
  call s:assert.not_equal(result, v:null)
  call s:assert.equal(result.url, 'https://example.com')
endfunction

" Test 27: URL with trailing question mark
function! s:suite.test_url_trailing_question() abort
  call s:set_line_and_cursor('Is it https://example.com?', 15)
  let result = mdlink#core#extractUrlAtCursor()
  call s:assert.not_equal(result, v:null)
  call s:assert.equal(result.url, 'https://example.com')
endfunction

" Test 28: URL with trailing greater-than
function! s:suite.test_url_trailing_greater() abort
  call s:set_line_and_cursor('<https://example.com>', 15)
  let result = mdlink#core#extractUrlAtCursor()
  call s:assert.not_equal(result, v:null)
  call s:assert.equal(result.url, 'https://example.com')
endfunction

" Test 29: Localhost URL
function! s:suite.test_localhost_url() abort
  call s:set_line_and_cursor('http://localhost:3000/api', 15)
  let result = mdlink#core#extractUrlAtCursor()
  call s:assert.not_equal(result, v:null)
  call s:assert.equal(result.url, 'http://localhost:3000/api')
endfunction

" Test 30: URL with subdomain
function! s:suite.test_url_with_subdomain() abort
  call s:set_line_and_cursor('https://api.dev.example.com/v1', 20)
  let result = mdlink#core#extractUrlAtCursor()
  call s:assert.not_equal(result, v:null)
  call s:assert.equal(result.url, 'https://api.dev.example.com/v1')
endfunction

" Test 31: Position information (1-based)
function! s:suite.test_position_1based() abort
  call s:set_line_and_cursor('Text https://example.com more', 15)
  let result = mdlink#core#extractUrlAtCursor()
  call s:assert.not_equal(result, v:null)
  call s:assert.equal(result.start, 6)  " 'h' is at position 6 (1-based)
  call s:assert.equal(result.end, 24)   " 'm' is at position 24 (1-based)
endfunction

" Test 32: Complex real-world URL
function! s:suite.test_complex_real_url() abort
  call s:set_line_and_cursor('https://github.com/vim/vim/issues/12345?q=is%3Aissue+is%3Aopen', 30)
  let result = mdlink#core#extractUrlAtCursor()
  call s:assert.not_equal(result, v:null)
  call s:assert.equal(result.url, 'https://github.com/vim/vim/issues/12345?q=is%3Aissue+is%3Aopen')
endfunction

" Test 33: URL at beginning of line (col 1)
function! s:suite.test_url_at_col_1() abort
  call s:set_line_and_cursor('https://example.com', 1)
  let result = mdlink#core#extractUrlAtCursor()
  call s:assert.not_equal(result, v:null)
  call s:assert.equal(result.url, 'https://example.com')
  call s:assert.equal(result.start, 1)
endfunction

" Test 34: Nested balanced parentheses with trailing period
function! s:suite.test_nested_parens_with_period() abort
  call s:set_line_and_cursor('See https://en.wikipedia.org/wiki/A_(B_(C)).', 30)
  let result = mdlink#core#extractUrlAtCursor()
  call s:assert.not_equal(result, v:null)
  call s:assert.equal(result.url, 'https://en.wikipedia.org/wiki/A_(B_(C))')
endfunction

" Test 35: URL with trailing colon (sentence)
function! s:suite.test_url_trailing_colon() abort
  call s:set_line_and_cursor('Link is: https://example.com:', 20)
  let result = mdlink#core#extractUrlAtCursor()
  call s:assert.not_equal(result, v:null)
  call s:assert.equal(result.url, 'https://example.com')
endfunction

" Test 36: Unbalanced closing paren (should trim)
function! s:suite.test_unbalanced_closing_paren() abort
  call s:set_line_and_cursor('https://example.com/foo)', 20)
  let result = mdlink#core#extractUrlAtCursor()
  call s:assert.not_equal(result, v:null)
  call s:assert.equal(result.url, 'https://example.com/foo')
endfunction

" Test 37: Unbalanced closing bracket (should trim)
function! s:suite.test_unbalanced_closing_bracket() abort
  call s:set_line_and_cursor('https://example.com/bar]', 20)
  let result = mdlink#core#extractUrlAtCursor()
  call s:assert.not_equal(result, v:null)
  call s:assert.equal(result.url, 'https://example.com/bar')
endfunction

" Test 38: Multiple unbalanced closers (trim both)
function! s:suite.test_multiple_unbalanced_closers() abort
  call s:set_line_and_cursor('https://example.com/baz])', 20)
  let result = mdlink#core#extractUrlAtCursor()
  call s:assert.not_equal(result, v:null)
  call s:assert.equal(result.url, 'https://example.com/baz')
endfunction

" Test 39: Balanced parens with unbalanced bracket
function! s:suite.test_balanced_parens_unbalanced_bracket() abort
  call s:set_line_and_cursor('https://example.com/path(a)]', 20)
  let result = mdlink#core#extractUrlAtCursor()
  call s:assert.not_equal(result, v:null)
  call s:assert.equal(result.url, 'https://example.com/path(a)')
endfunction

" Test 40: URL followed by punctuation and unbalanced bracket
function! s:suite.test_url_punct_and_unbalanced() abort
  call s:set_line_and_cursor('See https://example.com/test]).', 20)
  let result = mdlink#core#extractUrlAtCursor()
  call s:assert.not_equal(result, v:null)
  call s:assert.equal(result.url, 'https://example.com/test')
endfunction

" Test 41: Verify start/end consistency for replacement
function! s:suite.test_start_end_replacement_consistency() abort
  call s:set_line_and_cursor('Before https://example.com/path after', 20)
  let result = mdlink#core#extractUrlAtCursor()
  call s:assert.not_equal(result, v:null)

  let line = getline(1)
  let extracted_from_line = line[result.start - 1 : result.end - 1]
  call s:assert.equal(extracted_from_line, result.url)
endfunction

" Test 42: Start/end at beginning of line
function! s:suite.test_start_end_at_line_start() abort
  call s:set_line_and_cursor('https://example.com rest', 10)
  let result = mdlink#core#extractUrlAtCursor()
  call s:assert.not_equal(result, v:null)
  call s:assert.equal(result.start, 1)

  let line = getline(1)
  let extracted = line[result.start - 1 : result.end - 1]
  call s:assert.equal(extracted, result.url)
endfunction

" Test 43: Start/end with trailing trimmed content
function! s:suite.test_start_end_with_trimming() abort
  call s:set_line_and_cursor('URL: https://example.com.', 15)
  let result = mdlink#core#extractUrlAtCursor()
  call s:assert.not_equal(result, v:null)
  call s:assert.equal(result.url, 'https://example.com')

  let line = getline(1)
  let extracted = line[result.start - 1 : result.end - 1]
  call s:assert.equal(extracted, 'https://example.com')
  call s:assert.equal(line[result.end], '.')
endfunction
