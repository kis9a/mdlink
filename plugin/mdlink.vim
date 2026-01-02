scriptencoding utf-8
" mdlink - Convert URLs to Markdown links automatically
" Maintainer: kis9a
" License: MIT

if exists('g:loaded_mdlink') && g:loaded_mdlink
  finish
endif
let g:loaded_mdlink = 1

let s:save_cpo = &cpoptions
set cpoptions&vim

if !exists('g:mdlink_async')
  let g:mdlink_async = has('job') || has('nvim')
endif

highlight default link MdLinkPromptColor Question

command! MdLinkInput call mdlink#command#input()
command! MdLinkReplace call mdlink#command#replace()

let &cpoptions = s:save_cpo
unlet s:save_cpo
