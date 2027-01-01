#include <vector>
struct vector { float x, y; }; vector operator+(vector a, vector b) { return {a.x + b.x, a.y + b.y}; }
int main() { vector v{1, 2}; std::vector<int> w{1, 2, 3}; v = v + vector{3, 4}; return 0; }
