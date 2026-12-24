struct A { int a; }; 
struct F { A get() const; A &get(); static A st(int); static A &st(long); A operator()(int); A &operator()(long); };
struct H { A &r; H(F &f) : r(f.get()) {} };
struct H2 { A &r; H2(const F &f) : r(f.get()) {} };
int main() { return 0; }
