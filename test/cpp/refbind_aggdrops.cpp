struct A { int &r; };
int main() {
    const int c = 2;
    A a{c};
    return a.r;
}
