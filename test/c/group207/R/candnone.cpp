// THE CANDIDATES OF A CONSTRUCTOR THAT NO ARGUMENTS FIT, a template and the implicit ones (1.6.207; their notes since 1.6.280). It was `not lowered yet: statement'
struct U5 { template <class T, int N> U5(T (&)[N], int); int v; };
int main() {
  U5 u(1, 2);
  return 0;
}
