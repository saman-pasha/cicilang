struct S {
    int f(int &r = 5) { return r; }
};
int main() { S s; int i = 1; return s.f(i) - 1; }
