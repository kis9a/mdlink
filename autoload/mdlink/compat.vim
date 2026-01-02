scriptencoding utf-8
" mdlink/compat.vim - Vim/Neovim compatibility layer
" Maintainer: kis9a
" License: MIT

let s:save_cpo = &cpoptions
set cpoptions&vim

function! mdlink#compat#hasAsyncJob() abort
  return has('job') || has('nvim')
endfunction

function! mdlink#compat#isNvim() abort
  return has('nvim')
endfunction

" cmd_list: ['command', 'arg1', 'arg2', ...]
" Returns: {'output': string, 'exit_code': number}
function! mdlink#compat#runCommandSync(cmd_list) abort
  if type(a:cmd_list) != type([]) || empty(a:cmd_list)
    return {'output': '', 'exit_code': -1}
  endif

  let output = system(a:cmd_list)
  let exit_code = v:shell_error

  return {'output': output, 'exit_code': exit_code}
endfunction

" cmd_list: ['command', 'arg1', 'arg2', ...]
" callback: function(result, context)
"   result: {'output': string, 'exit_code': number}
"   context: arbitrary data passed through
function! mdlink#compat#runCommandAsync(cmd_list, callback, context) abort
  if type(a:cmd_list) != type([]) || empty(a:cmd_list)
    call a:callback({'output': '', 'exit_code': -1}, a:context)
    return
  endif

  let job_context = {
    \ 'callback': a:callback,
    \ 'context': a:context,
    \ 'output_data': []
    \ }

  if has('nvim')
    call s:nvimJobStart(a:cmd_list, job_context)
  elseif has('job')
    call s:vimJobStart(a:cmd_list, job_context)
  else
    let result = mdlink#compat#runCommandSync(a:cmd_list)
    call a:callback(result, a:context)
  endif
endfunction

function! s:nvimJobStart(cmd_list, context) abort
  call jobstart(a:cmd_list, {
    \ 'on_stdout': function('s:nvimJobStdout', [a:context]),
    \ 'on_exit': function('s:nvimJobExit', [a:context]),
    \ 'stdout_buffered': 1
    \ })
endfunction

function! s:nvimJobStdout(context, job_id, data, event) abort
  if a:job_id && a:event ==# '' | endif

  if !empty(a:data)
    call extend(a:context.output_data, a:data)
  endif
endfunction

function! s:nvimJobExit(context, job_id, exit_code, event) abort
  if a:job_id && a:event ==# '' | endif

  let lines = filter(copy(a:context.output_data), 'v:val !=# ""')
  let output = join(lines, "\n")

  let result = {'output': output, 'exit_code': a:exit_code}
  call a:context.callback(result, a:context.context)
endfunction

function! s:vimJobStart(cmd_list, context) abort
  call job_start(a:cmd_list, {
    \ 'out_mode': 'raw',
    \ 'out_cb': function('s:vimJobOut', [a:context]),
    \ 'exit_cb': function('s:vimJobExit', [a:context]),
    \ 'err_mode': 'nl',
    \ 'err_cb': function('s:vimJobErr', [a:context])
    \ })
endfunction

function! s:vimJobOut(context, channel, msg) abort
  if a:channel ==# 'unused' | endif

  let a:context.raw_output = get(a:context, 'raw_output', '') . a:msg
endfunction

function! s:vimJobErr(context, channel, msg) abort
  if a:channel ==# 'unused' | endif

  if !empty(a:msg)
    let a:context.stderr = get(a:context, 'stderr', [])
    call add(a:context.stderr, a:msg)
  endif
endfunction

function! s:vimJobExit(context, job, exit_code) abort
  if a:job ==# 'unused' | endif

  let output = get(a:context, 'raw_output', '')

  let result = {'output': output, 'exit_code': a:exit_code}
  call a:context.callback(result, a:context.context)
endfunction

let &cpoptions = s:save_cpo
unlet s:save_cpo
