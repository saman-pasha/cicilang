extern "C" int printf(const char *, ...);
namespace ns { struct bag { int k; friend int peek(const bag &b) { return b.k; } }; }
int main() { using namespace ns; bag a{1}; printf("%d\n", peek(a)); { ns::bag b{2}; return peek(b); } }
