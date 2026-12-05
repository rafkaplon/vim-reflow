" autoload/reflow.vim - Reflow a Visual selection across one more, one
" fewer or the same number of lines.
" Maintainer: Raf Kaplon
" License:    Distributed under the same terms as Vim itself. See :help license.

" Number of lines the words occupy when greedily wrapped at a:width.
function! s:WrapCount(lens, width) abort
    let l:count = 1
    let l:cur = -1
    for l:len in a:lens
        if l:cur >= 0 && l:cur + 1 + l:len > a:width
            let l:count += 1
            let l:cur = l:len
        else
            let l:cur = l:cur < 0 ? l:len : l:cur + 1 + l:len
        endif
    endfor
    return l:count
endfunction

" Smallest width at which the words fit in at most a:target lines.
function! s:MinWidth(lens, target) abort
    let l:lo = max(a:lens)
    let l:hi = eval(join(a:lens, '+')) + len(a:lens) - 1
    while l:lo < l:hi
        let l:mid = (l:lo + l:hi) / 2
        if s:WrapCount(a:lens, l:mid) <= a:target
            let l:hi = l:mid
        else
            let l:lo = l:mid + 1
        endif
    endwhile
    return l:lo
endfunction

" Comment leader strings from 'comments', longest first.
function! s:CommentLeaders() abort
    let l:leaders = []
    for l:part in split(&l:comments, '\\\@<!,')
        let l:str = trim(substitute(matchstr(l:part, ':\zs.*'), '\\\(.\)', '\1', 'g'))
        if l:str !=# ''
            call add(l:leaders, l:str)
        endif
    endfor
    return sort(l:leaders, {a, b -> len(b) - len(a)})
endfunction

" Split a line into [indent + comment leader + spaces, remaining text].
function! s:SplitLeader(line, leaders) abort
    let l:prefix = matchstr(a:line, '^\s*')
    let l:rest = a:line[len(l:prefix):]
    for l:ldr in a:leaders
        if stridx(l:rest, l:ldr) == 0 && l:rest[len(l:ldr)] =~# '^\s\=$'
            let l:ws = matchstr(l:rest[len(l:ldr):], '^\s*')
            let l:prefix .= l:ldr . l:ws
            let l:rest = l:rest[len(l:ldr) + len(l:ws):]
            break
        endif
    endfor
    return [l:prefix, l:rest]
endfunction

" Replace a:count lines starting at a:first with a:lines.
function! s:ReplaceLines(first, count, lines) abort
    let l:k = len(a:lines)
    call setline(a:first, a:lines[: min([a:count, l:k]) - 1])
    if l:k < a:count
        silent execute (a:first + l:k) . ',' . (a:first + a:count - 1) . 'delete _'
    elseif l:k > a:count
        call append(a:first + a:count - 1, a:lines[a:count :])
    endif
endfunction
" Reflow the last Visual Line selection with gq across one more
" (a:delta = 1), one fewer (a:delta = -1) or the same number (a:delta = 0) of
" lines. The user's 'textwidth' is not used; a width is computed and set only
" while gq runs.
function! s:Reflow(delta) abort
    let l:first = line("'<")
    let l:last = line("'>")
    let l:n = l:last - l:first + 1

    " Collect the words without indent or comment leaders.
    let l:leaders = s:CommentLeaders()
    let l:words = []
    let l:prefixw = -1
    for l:line in getline(l:first, l:last)
        let [l:prefix, l:rest] = s:SplitLeader(l:line, l:leaders)
        if l:prefixw < 0
            let l:prefixw = strdisplaywidth(l:prefix)
        endif
        call extend(l:words, split(l:rest))
    endfor
    if empty(l:words)
        normal! gv
        return
    endif
    let l:lens = map(copy(l:words), 'strdisplaywidth(v:val)')

    " Make gq use internal formatting with a temporary 'textwidth'.
    let l:save = [&l:textwidth, &l:formatexpr, &l:formatprg, &g:formatprg,
                \ &l:formatoptions, &joinspaces, &l:autoindent]
    setlocal formatexpr= formatprg= formatoptions+=q autoindent
    set formatprg= nojoinspaces

    let l:orig = getline(l:first, l:last)
    let l:k = l:n
    let l:ok = 0
    try
        " Try targets until gq changes the line count in the right direction
        " (or, for a:delta = 0, keeps it).
        let l:target = l:n + a:delta
        while l:target >= 1 && l:target <= len(l:words)
            let l:total = line('$')
            let &l:textwidth = l:prefixw + s:MinWidth(l:lens, l:target)
            silent execute 'normal! ' . l:first . 'GV' . l:last . 'Ggq'
            let l:k = l:n + line('$') - l:total
            if (a:delta > 0 && l:k > l:n) || (a:delta < 0 && l:k < l:n)
                        \ || (a:delta == 0 && l:k == l:n)
                let l:ok = 1
                break
            endif
            " Missed: put the original lines back and try the next target.
            if getline(l:first, l:first + l:k - 1) !=# l:orig
                call s:ReplaceLines(l:first, l:k, l:orig)
            endif
            let l:k = l:n
            if a:delta == 0
                break
            endif
            let l:target += a:delta
        endwhile
    finally
        let [&l:textwidth, &l:formatexpr, &l:formatprg, &g:formatprg,
                \ &l:formatoptions, &joinspaces, &l:autoindent] = l:save
    endtry

    if a:delta == 0 && !l:ok
        echo 'Reflow: cannot keep ' . l:n . ' lines'
    endif

    " Re-select the result so the mapping can be repeated.
    call setpos("'<", [0, l:first, 1, 0])
    call setpos("'>", [0, l:first + l:k - 1, 1, 0])
    normal! gv
endfunction

" Reflow the last Visual selection across one more line.
function! reflow#Grow() abort
    call s:Reflow(1)
endfunction

" Reflow the last Visual selection across one fewer line.
function! reflow#Shrink() abort
    call s:Reflow(-1)
endfunction

" Reflow the last Visual selection across the same number of lines.
function! reflow#Keep() abort
    call s:Reflow(0)
endfunction
