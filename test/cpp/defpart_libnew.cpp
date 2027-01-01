#include <functional>
struct K { K(int) {} };
int main() { std::reference_wrapper<int> *p = new std::reference_wrapper<int>(); (void)p; return 0; }
