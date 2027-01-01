// AN ENUMERATION'S VALUE FOR A PLAIN STRUCT (1.6.219)
enum E2 { q2 }; enum class G2 { c }; struct T2 { int q; };
int main() { E2 e = q2; T2 t2 = e; G2 g = G2::c; T2 t3 = g; return 0; }
