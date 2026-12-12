// CCLLIB'S POINTERS BESIDE `nullptr' IN C++ (1.6.132): the order of a unique_ptr and of a shared_ptr beside `nullptr', on
// either side, is the type macro's `_lt_nullptr_t' and `_gt_nullptr_t', `<=' and `>=' their negations; `p == 0' is the null
// pointer's form too. Each line is what std::unique_ptr and std::shared_ptr give
#include <cstdio>
#include <memory.pl>
int main() {
    unique_ptr<int> p = make_unique<int>(4);
    unique_ptr<int> q;
    shared_ptr<int> sp = make_shared<int>(6);
    shared_ptr<int> sq;
    std::printf("%d %d %d %d %d %d %d %d\n", p < nullptr, p > nullptr, p <= nullptr, p >= nullptr, q < nullptr, q > nullptr, q <= nullptr, q >= nullptr);
    std::printf("%d %d %d %d %d %d %d %d\n", sp < nullptr, sp > nullptr, sp <= nullptr, sp >= nullptr, sq < nullptr, sq > nullptr, sq <= nullptr, sq >= nullptr);
    std::printf("%d %d %d %d %d %d %d %d\n", nullptr < p, nullptr > p, nullptr <= p, nullptr >= p, nullptr < sq, nullptr > sq, nullptr <= sq, nullptr >= sq);
    std::printf("%d %d %d %d %d %d\n", p == 0, q == 0, sp != 0, 0 == sq, p == nullptr, nullptr != sq);
    return 0;
}
