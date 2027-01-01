struct A { int x; double &r; };
int main() {
    int i = 0;
    A a = {1, i};
    return a.x;
}
