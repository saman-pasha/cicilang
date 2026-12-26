struct Z;
void a6(double);
void a6(Z *);
int ff(int);
void a7(int);
void a7(Z *);
void a8(bool);
void a8(Z *);
void g(double);
int main() { a6(ff); a6(&ff); a7(ff);
 a8(ff); int (*p)(int) = ff; a6(p); a7(p);
 g(ff); }
