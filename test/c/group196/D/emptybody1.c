struct S { int a; }; 
int f3(struct S s) { while (s) ; return 0; }
int f4(struct S s) { if (s) ; for (; s; ) ; do ; while (s); return !s; }
int f5(struct S s) { while (undecl) ; if (undecl2) ; for (;undecl3;) ; return s ? 1 : 2; }
