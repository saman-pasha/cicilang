namespace std { template <class T, class U = T> struct vector { T *p; U u; vector(int); vector(int, int); }; }
struct vector { float x, y; }; vector operator+(vector a, vector b) { return {a.x + b.x, a.y + b.y}; }
int main() { vector v{1, 2}; std::vector<int> w{1}; v = v + vector{3, 4}; return 0; }
