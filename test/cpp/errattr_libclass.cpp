#include <string>
void g(std::string *) __attribute__((error("no")));
std::string gs;
int main() { g(&gs); return 0; }
