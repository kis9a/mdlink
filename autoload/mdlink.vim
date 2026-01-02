scriptencoding utf-8
" mdlink.vim - Public API
" Maintainer: kis9a
" License: MIT

let s:save_cpo = &cpoptions
set cpoptions&vim

function! mdlink#input() abort
  return mdlink#command#input()
endfunction

function! mdlink#replace() abort
  return mdlink#command#replace()
endfunction

let &cpoptions = s:save_cpo
unlet s:save_cpo
