struct s { int a; }; struct s { int a; };
void f(void) { struct s { int a; }; struct s { int a; }; enum e { A }; enum e { A }; struct s v = { 1 }; }
int main(void) { return 0; }
