int f(char *, const char *) { return 1; } int f(const char *, char *) { return 2; } int main() { return f("a", "b"); }
