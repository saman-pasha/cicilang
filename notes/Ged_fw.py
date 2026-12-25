exec(open('/tmp/claude-0/-home-user-cicili-lang/6160c171-71c3-5db9-9478-a20a639d4e51/scratchpad/m/end/Ged.py').read())
p='library/ccl_driver.pl'
r(p,"dr_fatal(P1, L, [M]), forall(member(t(NF, NL, NT), Ns), dr_note_line(NF, NL, [NT])).","dr_fatal(P1, L, [M]), forall(member(t(NF, NL, NT), Ns), dr_note_line(NF, NL, [NT])), dr_fw_missing_word(P1, L, M).")
r(p,"dr_fw_missing_note_m(F, L, M) :- dr_inc_macro_note(F, L), ( atom(M),","dr_fw_missing_note_m(F, L, M) :- dr_inc_macro_note(F, L), dr_fw_missing_word(F, L, M).\ndr_fw_missing_word(F, L, M) :- ( atom(M),")
