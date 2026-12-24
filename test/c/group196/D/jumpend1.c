/* what follows a jump's word is skipped to its `;', no statement of its own (1.6.196, 1.6.214) */
int f(int x) { while (x) { break 3; } return x; }
int h(int x) { goto e 5; e: return x; }
int i(int x) { return x 7; }
int last(void) { return zz; }
