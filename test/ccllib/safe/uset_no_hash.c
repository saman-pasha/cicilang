/* an unordered set of vectors: a vector has no hash */
#include <unordered_set.pl>
#include <vector.pl>
int main(void) {
    unordered_set<vector<int>> s;
    vector<int> v;
    push(v, 1);
    insert(s, v);
    return (int)len(s);
}
