// enumerators
extern "C" int printf(const char *, ...);
enum E : unsigned char { A = 1 }; namespace n { int k() { E e = A; return e * 100 + sizeof(e); } enum E : short { A = 9 }; int j() { E e = A; return e * 100 + sizeof(e); } }
int main() { printf("%d %d\n", n::k(), n::j()); }
