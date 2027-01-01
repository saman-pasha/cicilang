// AN RVALUE FOR A CONSTRUCTOR TEMPLATE'S REFERENCE PARAMETER, BY EACH INITIALIZATION (1.6.219)
struct K { template <class T> K(T &x) {} };
struct J { K k; J() : k(3) {} };
int main() { K a{3}; K *b = new K(3); int i = 3; K c(i); K d(4); J j; return 0; }
