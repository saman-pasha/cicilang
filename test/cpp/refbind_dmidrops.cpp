const int gc = 3;
struct A {
    int &r = gc;
    A() {}
};
int main() { A a; return a.r; }
