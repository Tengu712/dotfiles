let g:fern#renderer = "nerdfont"
let g:fern#default_hidden = 1
let g:fern#default_exclude = '^\%(\.git\|\.cache\|.*\.swp\|\.DS_Store\|target\|node_modules\)$'
let g:fern#disable_drawer_tabpage_isolation = 1
let g:fern#disable_drawer_smart_quit = 1

autocmd FileType fern setlocal nowrap nonumber nolist
autocmd FileType fern nmap <buffer><nowait> S <Plug>(fern-action-open:split)
autocmd FileType fern nmap <buffer><nowait> V <Plug>(fern-action-open:vsplit)

let s:fern_sync = {}
let s:fern_sync_gen = 0
let s:fern_quitting = 0

function! s:FernIsDrawer(bufnr)
	return fern#internal#drawer#is_left_drawer(bufname(a:bufnr))
endfunction

function! s:FernShow(stay)
	let t:fern_sync_gen = s:fern_sync_gen
	unlet! t:fern_drawer_auto_resize_width
	execute 'Fern ' . fnameescape(s:fern_sync.root) . ' -drawer -width=' . s:fern_sync.width . (a:stay ? ' -stay' : '')
endfunction

function! s:FernHide(tabcount)
	if empty(s:fern_sync) || tabpagenr('$') != a:tabcount
		return
	endif

	let s:fern_sync = {}

	for bufnr in filter(range(1, bufnr('$')), {_, b -> bufexists(b) && s:FernIsDrawer(b)})
		execute 'bwipeout ' . bufnr
	endfor
endfunction

function! s:FernOnTabEnter()
	if empty(s:fern_sync) || get(t:, 'fern_sync_gen', 0) == s:fern_sync_gen
		return
	endif

	if winnr('$') == 1 && s:FernIsDrawer(bufnr())
		call timer_start(0, {-> s:FernShow(1)})
	else
		call s:FernShow(1)
	endif
endfunction

function! s:FernCloseDrawerOnlyTabs()
	for tab in reverse(gettabinfo())
		if tabpagenr('$') > 1 && empty(filter(tab.windows, {_, w -> !s:FernIsDrawer(winbufnr(w))}))
			execute 'tabclose ' . tab.tabnr
		endif
	endfor
endfunction

function! s:FernOnWinClosed(winid)
	if !s:FernIsDrawer(winbufnr(a:winid))
		call timer_start(0, {-> s:FernCloseDrawerOnlyTabs()})
	elseif !s:fern_quitting && !empty(s:fern_sync)
		let tabcount = tabpagenr('$')
		call timer_start(0, {-> s:FernHide(tabcount)})
	endif
endfunction

function! s:FernOnQuitPre()
	let winnrs = filter(range(1, winnr('$')), {_, w -> s:FernIsDrawer(winbufnr(w))})
	if empty(winnrs) || winnr('$') - len(winnrs) != 1 || s:FernIsDrawer(bufnr())
		return
	endif

	let s:fern_quitting = 1

	for winnr in reverse(winnrs)
		execute winnr . 'close'
	endfor

	let s:fern_quitting = 0
	let tabcount = tabpagenr('$')
	call timer_start(0, {-> tabpagenr('$') == tabcount ? s:FernShow(1) : 0})
endfunction

function! OpenFern(width)
	let root = trim(system('git -C ' . shellescape(getcwd()) . ' rev-parse --show-toplevel'))
	if v:shell_error
		let root = getcwd()
	endif

	let s:fern_sync = {'root': root, 'width': empty(a:width) ? 30 : a:width}
	let s:fern_sync_gen += 1
	call s:FernShow(0)
endfunction

augroup FernSync
	autocmd!
	autocmd TabEnter * nested call s:FernOnTabEnter()
	autocmd WinClosed * call s:FernOnWinClosed(str2nr(expand('<amatch>')))
	autocmd QuitPre * call s:FernOnQuitPre()
augroup END

command! -nargs=? E call OpenFern(<q-args>)
