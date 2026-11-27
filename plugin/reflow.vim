" plugin/reflow.vim - Reflow a Visual selection across one more or one
" fewer line.
" Maintainer: Raf Kaplon
" License:    Distributed under the same terms as Vim itself. See :help license.

if exists('g:loaded_reflow') || &compatible
    finish
endif
let g:loaded_reflow = 1

xnoremap <silent> <Plug>(ReflowGrow)   :<C-u>call reflow#Grow()<CR>
xnoremap <silent> <Plug>(ReflowShrink) :<C-u>call reflow#Shrink()<CR>

if !get(g:, 'reflow_no_mappings', 0)
    if !hasmapto('<Plug>(ReflowGrow)', 'x') && maparg('<Leader>+', 'x') ==# ''
        xmap <Leader>+ <Plug>(ReflowGrow)
    endif
    if !hasmapto('<Plug>(ReflowShrink)', 'x') && maparg('<Leader>-', 'x') ==# ''
        xmap <Leader>- <Plug>(ReflowShrink)
    endif
endif
