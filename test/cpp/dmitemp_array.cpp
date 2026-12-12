struct Ag {
    int x;
    const int &c = 5;
};
int main() {
    Ag a[2]; return a[0].x;
}
