struct Ag {
    int x;
    const int &c = 5;
};
int main() {
    Ag *p = new Ag(); return p->x;
}
