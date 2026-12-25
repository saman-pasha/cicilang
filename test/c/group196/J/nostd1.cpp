std::vector<int> g1;
std::string g2;
std::vector<int> g3(int);
void g4(const std::string &s, int a) { a = zz1; }
struct S1 {
    std::vector<int> mv;
    std::string ms;
    void f(std::string t);
    int g(const std::vector<int> &w) { return zz2; }
};
int f1() {
    std::vector<int> v;
    std::vector<int> w(3), x;
    std::vector<int> *p;
    const std::vector<int> &r = 1;
    std::map<int, int> m;
    std::unique_ptr<int> q(new int);
    std::string s = "a";
    std::vector<std::string> vs;
    std::array<int, 3> ar;
    std::vector<std::vector<int>> vv;
    std::vector<const char *> vc;
    std::vector<int *> vp;
    std::cout << 1;
    v.push_back(1);
    s.size();
    return std::max(1, zz3) + zz4;
}
int f2() { return zz5; }
