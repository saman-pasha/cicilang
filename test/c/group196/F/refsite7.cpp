struct A { int a; };
struct F { A get() const; A &get(); }; F ff; const F cf{};
struct G { A &r; };
int main() { G ok{ff.get()}; G bad{cf.get()}; return 0; }
