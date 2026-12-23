// objects and parameters of a deprecated type's name are no uses of it (1.6.196)
enum [[deprecated]] Kd { kk };
struct [[deprecated]] Sz { int a; };
int use() { int Sz = 3; int kk = 2; return Sz + kk; }
int k2(int Kd) { return Kd; }
int main() { return use() + k2(1); }
