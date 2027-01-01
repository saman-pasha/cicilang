struct S { int a; }; const S &f() { return S{1}; } int main() { return 0; }
