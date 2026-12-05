# vim-reflow

Reflow a Visual selection with `gq` so it occupies exactly one more line, one
fewer line or the same number of lines. The narrowest width that achieves
this is computed for you; `'textwidth'` is only changed while `gq` runs.
Indentation and comment leaders are preserved, and the result is re-selected
so you can keep pressing the mapping.

## Installation

With [pathogen](https://github.com/tpope/vim-pathogen):

    git clone https://github.com/rafkaplon/vim-reflow ~/.vim/bundle/Reflow

Or with any other plugin manager, e.g. vim-plug: `Plug 'rafkaplon/vim-reflow'`.

Requires Vim 8.1 or later.

## Usage

| Visual mapping | `<Plug>` mapping        | Effect                 |
| -------------- | ----------------------- | ---------------------- |
| `<Leader>+`    | `<Plug>(ReflowGrow)`    | One more line          |
| `<Leader>-`    | `<Plug>(ReflowShrink)`  | One fewer line         |
| `<Leader>=`    | `<Plug>(ReflowKeep)`    | Same number of lines   |

To use different keys:

```vim
xmap <Leader>j <Plug>(ReflowGrow)
xmap <Leader>k <Plug>(ReflowShrink)
xmap <Leader>l <Plug>(ReflowKeep)
```

To disable the default mappings entirely:

```vim
let g:reflow_no_mappings = 1
```

See `:help reflow` for details.

## License

Distributed under the same terms as Vim itself. See `:help license`.

<!-- Created using Anthropic Claude. Remove after human review. -->
