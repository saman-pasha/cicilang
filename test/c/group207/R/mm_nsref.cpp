namespace n { struct S { int a; }; } const n::S s = {1}; n::S &r = s;
int main() { return 0; }
