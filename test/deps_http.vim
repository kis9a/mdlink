scriptencoding utf-8
" Test: mdlink deps/http layer with stub injection
" Tests external dependency isolation and mocking

let s:suite = themis#suite('deps_http')
let s:assert = themis#helper('assert')

" ============================================================================
" Setup and Teardown
" ============================================================================

function! s:suite.before_each() abort
  " Clean up any previous stub
  if exists('g:MdlinkHttpFetcher')
    unlet g:MdlinkHttpFetcher
  endif
endfunction

function! s:suite.after_each() abort
  " Clean up stub after each test
  if exists('g:MdlinkHttpFetcher')
    unlet g:MdlinkHttpFetcher
  endif
endfunction

" ============================================================================
" Stub Injection Tests (Sync)
" ============================================================================

function! s:suite.fetchSync_with_stub_injection() abort
  " Setup: Install a stub that returns mock HTML
  let g:MdlinkHttpFetcher = function('s:mockFetcherSuccess')

  " Execute: Call fetchSync
  let html = mdlink#deps#http#fetchSync('https://example.com')

  " Assert: Stub was called and returned mock HTML
  call s:assert.equals(html, '<html><head><title>Mock Title</title></head></html>')
endfunction

function! s:suite.fetchSync_with_stub_returns_empty() abort
  " Setup: Install a stub that returns empty (simulates error)
  let g:MdlinkHttpFetcher = function('s:mockFetcherError')

  " Execute: Call fetchSync
  let html = mdlink#deps#http#fetchSync('https://example.com')

  " Assert: Stub returned empty string
  call s:assert.equals(html, '')
endfunction

" ============================================================================
" Stub Injection Tests (Async)
" ============================================================================

function! s:suite.fetchAsync_with_stub_injection() abort
  " Setup: Install a stub that returns mock HTML
  let g:MdlinkHttpFetcher = function('s:mockFetcherSuccess')
  let s:async_result = v:null

  " Execute: Call fetchAsync
  call mdlink#deps#http#fetchAsync('https://example.com', function('s:asyncCallback'), {})

  " Assert: Callback was invoked with mock HTML
  call s:assert.equals(s:async_result, '<html><head><title>Mock Title</title></head></html>')
endfunction

function! s:suite.fetchAsync_with_stub_returns_empty() abort
  " Setup: Install a stub that returns empty (simulates error)
  let g:MdlinkHttpFetcher = function('s:mockFetcherError')
  let s:async_result = v:null

  " Execute: Call fetchAsync
  call mdlink#deps#http#fetchAsync('https://example.com', function('s:asyncCallback'), {})

  " Assert: Callback was invoked with empty string
  call s:assert.equals(s:async_result, '')
endfunction

" ============================================================================
" Mock Functions
" ============================================================================

" Mock fetcher that returns successful HTML
function! s:mockFetcherSuccess(url, opts) abort
  " opts.async is provided by caller (0 for sync, 1 for async)
  if a:url ==# '' || a:opts == {} | endif  " Suppress unused warnings
  return '<html><head><title>Mock Title</title></head></html>'
endfunction

" Mock fetcher that returns error (empty string)
function! s:mockFetcherError(url, opts) abort
  if a:url ==# '' || a:opts == {} | endif  " Suppress unused warnings
  return ''
endfunction

" Callback for async tests
function! s:asyncCallback(html, context) abort
  if a:context == {} | endif  " Suppress unused warning
  let s:async_result = a:html
endfunction
