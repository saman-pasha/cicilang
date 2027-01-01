struct Ag {
    int x;
    const int &c = 5;
};
int main() {
    Ag h = Ag(); return h.x;
}
