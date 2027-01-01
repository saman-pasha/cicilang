int anon(int x) { return x + 1; }
namespace n { int anon = 5; }
extern int other(int) __asm__("_Z4anoni");
extern int obj __asm__("_ZN1n4anonE");
int main() { return other(1) - 2 + obj - 5; }
