// EACH BASE AND EACH MEMBER THAT A CONSTRUCTOR CANNOT MAKE (1.6.219)
struct M { M(int); }; struct N { N(char *); };
struct F { M q; N r; int k; F() : k(1) {} F(int) {} };
struct G : M, N { G() {} };
int main() { return 0; }
