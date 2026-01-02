# mdlink

Convert URLs to Markdown links automatically by fetching page titles.

## Installation

Use your favorite plugin manager.

Example: [vim-plug](https://github.com/junegunn/vim-plug)

```vim
Plug 'kis9a/mdlink'
```

## Features

- **Automatically fetch page titles** from URLs using curl
- **Convert plain URLs to Markdown links** `[title](url)`
- **Async support** (Vim 8+ / Neovim) - no blocking during network requests
- **Robust URL detection** with query parameters and trailing punctuation handling
- **Secure curl execution** - shell injection protection via list-form system()
- **HTML entity decoding** in titles (including numeric references)
- **Smart title escaping** - brackets and backslashes properly escaped
- **Buffer change detection** - prevents accidental insertions if buffer modified
- **Configurable timeouts** - 5s connect, 10s max (prevents hanging)
- **Markdown-aware URL extraction** - handles `(https://example.com)`, `https://example.com.`, etc.
- **Balanced bracket detection** - preserves URLs with balanced parentheses (e.g., Wikipedia links)

## Usage

### Commands

#### `:MdLinkInput`

Prompt for a URL, fetch its page title, and insert a Markdown link at cursor.

```vim
:MdLinkInput
Link > https://example.com
" Inserts: [Example Domain](https://example.com)
```

#### `:MdLinkReplace`

Extract the URL at cursor, fetch its page title, and replace with Markdown link.

```vim
" Before: https://example.com
:MdLinkReplace
" After: [Example Domain](https://example.com)
```

### Functions

#### `mdlink#input()`

Public API for inserting a Markdown link from user input.

```vim
call mdlink#input()
```

#### `mdlink#replace()`

Public API for replacing URL at cursor with Markdown link.

```vim
call mdlink#replace()
```

### Options

#### `g:mdlink_async`

Enable or disable asynchronous mode for HTTP requests.

Default: Auto-detect based on Vim/Neovim capabilities

```vim
" Force synchronous mode
let g:mdlink_async = 0

" Force asynchronous mode
let g:mdlink_async = 1
```

## Configuration

### Key Mappings (Example)

Add to `~/.vim/ftplugin/markdown.vim` or `~/.config/nvim/ftplugin/markdown.vim`:

```vim
nnoremap <buffer> mi :MdLinkInput<CR>
nnoremap <buffer> ml :MdLinkReplace<CR>
```

## Requirements

- Vim 8.0+ or Neovim 0.5+
- curl command

## Architecture

mdlink follows the [vimplugin-cookbook](https://github.com/kis9a/vimplugin-cookbook) architecture:

- **plugin/mdlink.vim** - Entry point (commands, settings)
- **autoload/mdlink.vim** - Public API
- **autoload/mdlink/command.vim** - Command implementations
- **autoload/mdlink/core.vim** - Pure logic (URL extraction, parsing)
- **autoload/mdlink/compat.vim** - Vim/Neovim compatibility (job/channel)
- **autoload/mdlink/deps/http.vim** - External dependency isolation (curl)

See `:help mdlink-architecture` for details.

## License

MIT
