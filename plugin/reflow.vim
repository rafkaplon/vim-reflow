" plugin/reflow.vim - Reflow a Visual selection across one more, one
" fewer or the same number of lines.
" Maintainer: Raf Kaplon
" License:    Distributed under the same terms as Vim itself. See :help license.

if exists('g:loaded_reflow') || &compatible
    finish
endif
let g:loaded_reflow = 1

xnoremap <silent> <Plug>(ReflowGrow)   :<C-u>call reflow#Grow()<CR>
xnoremap <silent> <Plug>(ReflowShrink) :<C-u>call reflow#Shrink()<CR>
xnoremap <silent> <Plug>(ReflowKeep)   :<C-u>call reflow#Keep()<CR>

if !get(g:, 'reflow_no_mappings', 0)
    if !hasmapto('<Plug>(ReflowGrow)', 'x') && maparg('<Leader>+', 'x') ==# ''
        xmap <Leader>+ <Plug>(ReflowGrow)
    endif
    if !hasmapto('<Plug>(ReflowShrink)', 'x') && maparg('<Leader>-', 'x') ==# ''
        xmap <Leader>- <Plug>(ReflowShrink)
    endif
    if !hasmapto('<Plug>(ReflowKeep)', 'x') && maparg('<Leader>=', 'x') ==# ''
        xmap <Leader>= <Plug>(ReflowKeep)
    endif
endif
