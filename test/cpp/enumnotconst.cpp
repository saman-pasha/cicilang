// An enumerator whose initializer folds nowhere is refused (0.160), in clang++'s words since 1.6.94 ("not an integral constant
// expression"): it took the value after the one before it, silently
int seed();
enum Bad { A = 1, B = seed(), C };
int main() { return C; }
