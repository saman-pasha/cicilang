#include <string>
union U { std::string s; int i; U() : i(3) {} };
int main() { U u; return u.i; }
