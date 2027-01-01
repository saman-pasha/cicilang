struct A { int i; };
int main() { char s[8]; A *p = ::new((void *)s) A; return p == nullptr; }
