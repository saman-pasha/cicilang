namespace n { enum e { t = 11 }; int f(e k) { return 1; } } int f(n::e) { return 2; }
int main() { return f(n::t); }
