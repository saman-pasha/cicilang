struct S {
    S(int &r = 5) {}
};
int main() { int i = 0; S s(i); return 0; }
