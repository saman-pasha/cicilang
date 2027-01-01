int gi;
struct A {
    double &r = gi;
};
int main() { A a; return 0; }
