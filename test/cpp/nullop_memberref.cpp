struct S { int v; int operator-(const int &k) { return v - k; } };
int main() { S s{1}; return s - nullptr; }
