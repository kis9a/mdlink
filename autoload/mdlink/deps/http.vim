scriptencoding utf-8
" mdlink/deps/http.vim - External HTTP dependency layer
" Maintainer: kis9a
" License: MIT

let s:save_cpo = &cpoptions
set cpoptions&vim

function! s:buildCurlCommand(url) abort
  return [
    \ 'curl',
    \ '-fsSL',
    \ '--compressed',
    \ '--connect-timeout', '5',
    \ '--max-time', '10',
    \ '-A', 'Mozilla/5.0 (compatible; vim-mdlink/1.0)',
    \ a:url
    \ ]
endfunction

function! mdlink#deps#http#fetchSync(url) abort
  " Stub injection for testing (g:MdlinkHttpFetcher)
  if exists('g:MdlinkHttpFetcher') && type(g:MdlinkHttpFetcher) == type(function('tr'))
    return call(g:MdlinkHttpFetcher, [a:url, {'async': 0}])
  endif

  if !executable('curl')
    redraw
    echohl WarningMsg
    echo 'curl command not found. Please install curl.'
    echohl NONE
    return ''
  endif

  let cmd = s:buildCurlCommand(a:url)

  redraw
  echo 'Fetching link title...'

  let result = mdlink#compat#runCommandSync(cmd)

  if result.exit_code != 0
    redraw
    echohl WarningMsg
    echo 'Failed to fetch URL (curl exit code: ' . result.exit_code . ')'
    echohl NONE
    return ''
  endif

  return result.output
endfunction

" callback: function(html_or_empty_string, context)
" context: arbitrary data passed to callback
function! mdlink#deps#http#fetchAsync(url, callback, context) abort
  if exists('g:MdlinkHttpFetcher') && type(g:MdlinkHttpFetcher) == type(function('tr'))
    let html = call(g:MdlinkHttpFetcher, [a:url, {'async': 1}])
    call a:callback(html, a:context)
    return
  endif

  if !executable('curl')
    redraw
    echohl WarningMsg
    echo 'curl command not found. Please install curl.'
    echohl NONE
    call a:callback('', a:context)
    return
  endif

  let cmd = s:buildCurlCommand(a:url)

  redraw
  echo 'Fetching link title (async)...'

  let Wrapped_callback = function('s:asyncFetchCallback', [a:callback, a:context, a:url])
  call mdlink#compat#runCommandAsync(cmd, Wrapped_callback, {})
endfunction

function! s:asyncFetchCallback(user_callback, user_context, url, result, compat_context) abort
  if a:compat_context == {} | endif

  if a:result.exit_code != 0
    redraw
    echohl WarningMsg
    echo 'Failed to fetch title from: ' . a:url
    echohl NONE
    call a:user_callback('', a:user_context)
    return
  endif

  call a:user_callback(a:result.output, a:user_context)
endfunction

let &cpoptions = s:save_cpo
unlet s:save_cpo
