struct Inc;
struct A { int a; }; void ta(A *); void tb(int, A *); struct S { A *m; S(Inc *i) : m(i) { } }; union U; void tu(U *);
A *f(Inc *i) { return i; }
int main() {
  Inc *in = 0; A *c = in; ta(in); tb(1, in); A *arr[1] = { in }; Inc *i2 = c; int *ip = in; U *u = in; A *cc = (A *)in; in = (Inc *)c; bool b = in == c;
}
