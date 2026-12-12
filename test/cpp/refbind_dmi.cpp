struct A {
    int &r = 5;
    A() {}
};
int main() { A a; return a.r; }
