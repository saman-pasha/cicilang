struct Tok { enum Kind { Num = 3, Op } kind; double val; }; struct Tk { enum Kind { Num = 3, Op }; int k; static int s; int m(); };
void h() { Tok::Kind k = Tok::Nope; }
void i() { int k = Tk::Nope; }
int j() { return Tk::nope(); }
int k() { return Tok::nope(); }
Tok::Bad b;
