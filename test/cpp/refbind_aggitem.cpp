struct A { int &r; };
int main() {
    A a{5};
    return a.r;
}
