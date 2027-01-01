struct A { int a; };
A mk(int); A &mk(long); 
void f(A &r = mk(1L)); void g(A &r = mk(1)); 
int main() { f(); return 0; }
