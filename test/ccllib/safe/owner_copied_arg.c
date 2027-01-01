/* refused (1.6.141): a vector's element that owns, handed by value out of the place that w[0] gives -- assign keeps
   copies of it beside the element that the vector frees */
#include <vector.pl>
int main(void) {
    vector<vector<int>> w;
    vector<int> a;
    push(a, 1);
    push(w, a);
    assign(w, 2, w[0]);
    return 0;
}
