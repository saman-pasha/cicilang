// AN RVALUE FOR A FUNCTION TEMPLATE'S REFERENCE PARAMETER (1.6.219)
struct K { template <class T> K(T &x) {} };
int main() { K k(3); return 0; }
