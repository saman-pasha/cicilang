namespace n { int a[2] = { }; }
int main() { int & a = * (n::a + 1); }
