S=/tmp/claude-0/-home-user-cicili-lang/6160c171-71c3-5db9-9478-a20a639d4e51/scratchpad; M=$S/m; cd $M/scratch/Gm; rm -rf dbg tr.txt; mkdir dbg; cp -r $M/end/Gt/bin $M/end/Gt/library dbg/; ln -s $M/end/Gt/module dbg/module
echo "zz_tr(X) :- open('$M/scratch/Gm/tr.txt', append, Zs), writeq(Zs, X), nl(Zs), close(Zs)." >> dbg/library/ccl_ir.pl
