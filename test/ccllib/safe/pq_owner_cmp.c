/* refused (1.6.141): a priority_queue of vectors orders them by their `<': a comparison's name would take them by
   value, each call a move */
#include <vector.pl>
#include <queue.pl>
static int later(vector<int> a, vector<int> b) { return len(a) < len(b); }
int main(void) {
    priority_queue<vector<int>, later> pq;
    return (int)len(pq);
}
