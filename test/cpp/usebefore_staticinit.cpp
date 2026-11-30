struct S { static int k; };
int S::k = later();
int later() { return 1; }
int main() { return S::k - 1; }
