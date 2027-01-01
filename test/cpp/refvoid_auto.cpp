void f() {}
int main() {
    auto &r = f(); (void)r;
    return 0;
}
