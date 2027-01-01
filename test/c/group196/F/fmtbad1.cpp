#include <format>
// clang++'s error line; the notes of its evaluator's calls are not said (RULES.md, Not done)
int main() { auto s = std::format("{:s}", 12); auto t = std::format("{:.{}}", 1.5, "x"); return (int)(s.size() + t.size()); }
