#include <string>
union U { std::string s; int i; };
int main() { U u; return 0; }
