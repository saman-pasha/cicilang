/* stops that no other line of the directory reaches: an enumerator list's first word, a word before the closing brace, a return's bracket, a subscript's and a call's end, a parameter list with no parenthesis (1.6.214) */
struct p { int v; };
int a9[3];
int g(int);
int g0(int a) { static }
int g1(int a) { int }
int g2(int a) { sizeof }
int g3(int a) { switch (a) { case } return 0; }
int g4(int a) { return a ); }
int g5(int a) { return a ]; }
int g6(int a) { a9[1); return a; }
int g7(int a) { int b = a9[1}; return b; }
int g8(int a) { enum {, q1 }; return a; }
int g9(int a) { enum e9 {; }; return a; }
int h0(int a) { int ) return a; }
int h1(int a) { a9[1}
int h2(int a) { return (a }
int h3(int a) { return a9[1 }
int h4(int a) { return g(a }
int h5(int a) { int b = g(a}; return b; }
int h6(int a) { int b = (a}; return b; }
int h7(int a) { switch (a) { default
  } return 0; }
int jg7(int a) { return); }
int jg8(int a) { return]; }
int jg9(int a) { if (a) return ) 1; return a; }
int jh0(int a) { return }
int jh1(int a) { return , a; }
int jh2(int a) { return = a; }
int jh3(int a) { return / a; }
int jh4(int a) { return ? 1 : 2; }
int jh5(int a) { return int; }
int jh6(int a) { return : a; }
int jh7(int a) { return ( ; }
int jh8(int a) { return a + ; }
int jh9(int a) { return if (a) 1; }
int ji0(int a) { return . a; }
struct p *q) { }
int h8(int a) { return a; }
