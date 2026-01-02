scriptencoding utf-8

let s:suite = themis#suite('markdown_escaping')
let s:assert = themis#helper('assert')


function! s:suite.before_each() abort
  unlet! g:loaded_mdlink
  execute 'source plugin/mdlink.vim'
  unlet! g:loaded_mdlink
  execute 'source plugin/mdlink.vim'
endfunction

function! s:suite.test_basic_title_no_escape() abort
  let result = mdlink#core#escapeMdTitle('Simple Title')
  call s:assert.equal(result, 'Simple Title')
endfunction

function! s:suite.test_escape_opening_bracket() abort
  let result = mdlink#core#escapeMdTitle('Title [with bracket')
  call s:assert.equal(result, 'Title \[with bracket')
endfunction

function! s:suite.test_escape_closing_bracket() abort
  let result = mdlink#core#escapeMdTitle('Title with] bracket')
  call s:assert.equal(result, 'Title with\] bracket')
endfunction

function! s:suite.test_escape_both_brackets() abort
  let result = mdlink#core#escapeMdTitle('Title [with brackets]')
  call s:assert.equal(result, 'Title \[with brackets\]')
endfunction

function! s:suite.test_escape_backslash() abort
  let result = mdlink#core#escapeMdTitle('Title\with\backslash')
  call s:assert.equal(result, 'Title\\with\\backslash')
endfunction

" Test 6: Title with backslash and bracket (order test)
function! s:suite.test_escape_backslash_and_bracket() abort
  " Backslash must be escaped first to avoid double-escaping
  let result = mdlink#core#escapeMdTitle('Title \[bracket]')
  call s:assert.equal(result, 'Title \\\[bracket\]')
endfunction

function! s:suite.test_multiple_brackets() abort
  let result = mdlink#core#escapeMdTitle('[A] and [B] and [C]')
  call s:assert.equal(result, '\[A\] and \[B\] and \[C\]')
endfunction

function! s:suite.test_nested_brackets() abort
  let result = mdlink#core#escapeMdTitle('Outer [Inner [Deep]]')
  call s:assert.equal(result, 'Outer \[Inner \[Deep\]\]')
endfunction

function! s:suite.test_empty_string() abort
  let result = mdlink#core#escapeMdTitle('')
  call s:assert.equal(result, '')
endfunction

function! s:suite.test_only_special_chars() abort
  let result = mdlink#core#escapeMdTitle('[\]')
  call s:assert.equal(result, '\[\\\]')
endfunction

function! s:suite.test_make_link_normal() abort
  let result = mdlink#core#makeMdLink('Example Site', 'https://example.com')
  call s:assert.equal(result, '[Example Site](https://example.com)')
endfunction

function! s:suite.test_make_link_brackets() abort
  let result = mdlink#core#makeMdLink('Site [2024]', 'https://example.com')
  call s:assert.equal(result, '[Site \[2024\]](https://example.com)')
endfunction

function! s:suite.test_make_link_backslash() abort
  let result = mdlink#core#makeMdLink('C:\Path\File', 'https://example.com')
  call s:assert.equal(result, '[C:\\Path\\File](https://example.com)')
endfunction

function! s:suite.test_wikipedia_title() abort
  let result = mdlink#core#escapeMdTitle('Example (disambiguation)')
  call s:assert.equal(result, 'Example (disambiguation)')
endfunction

function! s:suite.test_unicode_title() abort
  let result = mdlink#core#escapeMdTitle('タイトル [日本語]')
  call s:assert.equal(result, 'タイトル \[日本語\]')
endfunction

function! s:suite.test_emoji_and_bracket() abort
  let result = mdlink#core#escapeMdTitle('Hello 😀 [World]')
  call s:assert.equal(result, 'Hello 😀 \[World\]')
endfunction

function! s:suite.test_multiple_backslashes() abort
  let result = mdlink#core#escapeMdTitle('Path\\to\\file')
  call s:assert.equal(result, 'Path\\\\to\\\\file')
endfunction

function! s:suite.test_backslash_at_end() abort
  let result = mdlink#core#escapeMdTitle('Title\')
  call s:assert.equal(result, 'Title\\')
endfunction

function! s:suite.test_bracket_at_start() abort
  let result = mdlink#core#escapeMdTitle('[Title')
  call s:assert.equal(result, '\[Title')
endfunction

function! s:suite.test_bracket_at_end() abort
  let result = mdlink#core#escapeMdTitle('Title]')
  call s:assert.equal(result, 'Title\]')
endfunction

function! s:suite.test_complex_escape_integration() abort
  let result = mdlink#core#makeMdLink('A\B [C]', 'https://example.com')
  call s:assert.equal(result, '[A\\B \[C\]](https://example.com)')
endfunction

" Test 22: Extreme value - only special chars with makeMdLink
function! s:suite.test_extreme_special_chars_link() abort
  " Input: []\
  " After escaping: \ → \\, [ → \[, ] → \]
  " Result: \[\]\\
  let result = mdlink#core#makeMdLink('[]\', 'https://example.com')
  call s:assert.equal(result, '[\[\]\\](https://example.com)')
endfunction

function! s:suite.test_realistic_path_escaping() abort
  let result = mdlink#core#escapeMdTitle('C:\Program Files\App [v2.0]')
  call s:assert.equal(result, 'C:\\Program Files\\App \[v2.0\]')
endfunction
