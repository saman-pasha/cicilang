enum class En { a, b }; int f(int &&); int f(const char *); int main() { return f(En::a); }
