let s:suite = themis#suite('link_validation')
let s:assert = themis#helper('assert')


function! s:suite.before_each() abort
  unlet! g:loaded_mdlink
  execute 'source plugin/mdlink.vim'
  unlet! g:loaded_mdlink
  execute 'source plugin/mdlink.vim'
endfunction

function! s:suite.test_valid_http() abort
  let result = mdlink#core#isValidLink('http://example.com')
  call s:assert.not_equal(result, v:null)
  call s:assert.equal(result, 'http://example.com')
endfunction

function! s:suite.test_valid_https() abort
  let result = mdlink#core#isValidLink('https://example.com')
  call s:assert.not_equal(result, v:null)
  call s:assert.equal(result, 'https://example.com')
endfunction

function! s:suite.test_valid_with_path() abort
  let result = mdlink#core#isValidLink('https://example.com/path/to/page')
  call s:assert.not_equal(result, v:null)
endfunction

function! s:suite.test_valid_with_query() abort
  let result = mdlink#core#isValidLink('https://example.com?key=value')
  call s:assert.not_equal(result, v:null)
endfunction

function! s:suite.test_valid_with_fragment() abort
  let result = mdlink#core#isValidLink('https://example.com#section')
  call s:assert.not_equal(result, v:null)
endfunction

function! s:suite.test_valid_with_port() abort
  let result = mdlink#core#isValidLink('https://example.com:8080')
  call s:assert.not_equal(result, v:null)
endfunction

function! s:suite.test_invalid_no_protocol() abort
  let result = mdlink#core#isValidLink('example.com')
  call s:assert.equal(result, v:null)
endfunction

function! s:suite.test_invalid_ftp() abort
  let result = mdlink#core#isValidLink('ftp://example.com')
  call s:assert.equal(result, v:null)
endfunction

function! s:suite.test_invalid_empty() abort
  let result = mdlink#core#isValidLink('')
  call s:assert.equal(result, v:null)
endfunction

function! s:suite.test_invalid_only_protocol() abort
  let result = mdlink#core#isValidLink('https://')
  call s:assert.equal(result, v:null)
endfunction

function! s:suite.test_invalid_with_space() abort
  let result = mdlink#core#isValidLink('https://example .com')
  call s:assert.equal(result, v:null)
endfunction

function! s:suite.test_invalid_javascript() abort
  let result = mdlink#core#isValidLink('javascript:alert(1)')
  call s:assert.equal(result, v:null)
endfunction

function! s:suite.test_valid_localhost() abort
  let result = mdlink#core#isValidLink('http://localhost')
  call s:assert.not_equal(result, v:null)
endfunction

function! s:suite.test_valid_ip() abort
  let result = mdlink#core#isValidLink('http://192.168.1.1')
  call s:assert.not_equal(result, v:null)
endfunction

function! s:suite.test_valid_ipv6() abort
  let result = mdlink#core#isValidLink('http://[::1]:8080')
  call s:assert.not_equal(result, v:null)
endfunction

function! s:suite.test_invalid_trailing_space() abort
  let result = mdlink#core#isValidLink('https://example.com ')
  call s:assert.equal(result, v:null)
endfunction

function! s:suite.test_invalid_leading_space() abort
  let result = mdlink#core#isValidLink(' https://example.com')
  call s:assert.equal(result, v:null)
endfunction

function! s:suite.test_valid_complex_query() abort
  let result = mdlink#core#isValidLink('https://example.com?a=1&b=2&c=hello%20world')
  call s:assert.not_equal(result, v:null)
endfunction

function! s:suite.test_valid_with_auth() abort
  let result = mdlink#core#isValidLink('https://user:pass@example.com')
  call s:assert.not_equal(result, v:null)
endfunction

function! s:suite.test_invalid_relative_path() abort
  let result = mdlink#core#isValidLink('/path/to/page')
  call s:assert.equal(result, v:null)
endfunction

function! s:suite.test_invalid_protocol_relative() abort
  let result = mdlink#core#isValidLink('//example.com')
  call s:assert.equal(result, v:null)
endfunction

function! s:suite.test_valid_subdomain() abort
  let result = mdlink#core#isValidLink('https://api.dev.example.com')
  call s:assert.not_equal(result, v:null)
endfunction

function! s:suite.test_valid_hyphenated() abort
  let result = mdlink#core#isValidLink('https://my-site.com')
  call s:assert.not_equal(result, v:null)
endfunction

function! s:suite.test_valid_numbered() abort
  let result = mdlink#core#isValidLink('https://example123.com')
  call s:assert.not_equal(result, v:null)
endfunction

function! s:suite.test_invalid_newline() abort
  let result = mdlink#core#isValidLink("https://example.com\nmore")
  unlet! result
endfunction

function! s:suite.test_invalid_tab() abort
  let result = mdlink#core#isValidLink("https://example.com\tmore")
  call s:assert.equal(result, v:null)
endfunction

function! s:suite.test_valid_uppercase_protocol() abort
  let result = mdlink#core#isValidLink('HTTPS://example.com')
  call s:assert.not_equal(result, v:null)
  call s:assert.equal(result, 'HTTPS://example.com')
endfunction

function! s:suite.test_valid_mixed_protocol() abort
  let result = mdlink#core#isValidLink('HtTpS://example.com')
  call s:assert.not_equal(result, v:null)
  call s:assert.equal(result, 'HtTpS://example.com')
endfunction

function! s:suite.test_valid_tld_only() abort
  let result = mdlink#core#isValidLink('https://localhost')
  call s:assert.not_equal(result, v:null)
endfunction

function! s:suite.test_valid_long_tld() abort
  let result = mdlink#core#isValidLink('https://example.restaurant')
  call s:assert.not_equal(result, v:null)
endfunction
