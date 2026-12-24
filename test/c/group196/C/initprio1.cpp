struct S { S(); int a; };
int a __attribute__((init_priority(200)));
S c __attribute__((init_priority(50)));
struct P { int a; }; P p __attribute__((init_priority(200)));
int main() { static S e __attribute__((init_priority(200))); S f __attribute__((init_priority(200))); return 0; }
S h __attribute__((init_priority(70000)));
S arr[2] __attribute__((init_priority(200)));
template <class T> struct TT { T v; TT(); }; TT<int> ti __attribute__((init_priority(300))); typedef S TS; TS ts __attribute__((init_priority(400))); int *ip __attribute__((init_priority(400))); enum En { X }; En en __attribute__((init_priority(400)));
