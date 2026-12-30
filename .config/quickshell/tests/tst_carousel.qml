import QtQuick
import QtTest
import "../wallpaper"

TestCase {
    name: "carousel"
    when: windowShown
    width: 1400; height: 420
    visible: true

    Component { id: factory; Carousel { width: 1400; height: 420 } }

    function list(n) {
        return Array.from({ length: n }, (_, i) => ({ path: "/w/" + i, name: "" + i, kind: "image", thumb: "/w/" + i }))
    }

    function test_centers_current_data() {
        const rows = []
        for (const n of [1, 2, 3, 5, 9])
            for (let i = 0; i < n; i++) rows.push({ tag: i + "of" + n, n: n, i: i })
        return rows
    }

    // The wallpaper in use is selected AND drawn in the middle
    function test_centers_current(row) {
        const view = createTemporaryObject(factory, this, { currentPath: "/w/" + row.i })
        view.model = list(row.n)
        wait(400)
        compare(view.currentIndex, row.i)
        const item = view.currentItem
        fuzzyCompare(item.x + item.width / 2, view.width / 2, 2)
    }

    // In the real window the list arrives before the compositor gives it a size
    function test_centers_current_when_sized_late_data() { return test_centers_current_data() }

    function test_centers_current_when_sized_late(row) {
        const view = createTemporaryObject(factory, this, { width: 0, height: 0, currentPath: "/w/" + row.i })
        view.model = list(row.n)
        wait(100)
        view.width = 1840
        view.height = 420
        wait(400)
        compare(view.currentIndex, row.i)
        const item = view.currentItem
        fuzzyCompare(item.x + item.width / 2, view.width / 2, 2)
    }

    // Arrow keys keep the selection in the middle
    function test_centered_after_moving() {
        const view = createTemporaryObject(factory, this, { currentPath: "/w/0" })
        view.model = list(5)
        wait(400)
        view.incrementCurrentIndex()
        wait(600)
        compare(view.currentIndex, 1)
        fuzzyCompare(view.currentItem.x + view.currentItem.width / 2, view.width / 2, 2)
    }

    // Thumbnails sit on a wheel: the selected one on top, the rest falling away and tilted
    function test_forms_a_wheel() {
        const view = createTemporaryObject(factory, this, { currentPath: "/w/4" })
        view.model = list(9)
        wait(500)
        const mid = i => { const d = view.itemAtIndex(i); return { x: d.x + d.width / 2, y: d.y + d.height / 2, r: d.rotation } }
        const c = mid(4), l = mid(3), r = mid(5), l2 = mid(2), r2 = mid(6)
        verify(l.y > c.y + 10 && r.y > c.y + 10, "neighbours lower than the selected one")
        verify(l2.y > l.y + 20 && r2.y > r.y + 20, "curve keeps falling")
        fuzzyCompare(l.y, r.y, 2)
        fuzzyCompare(c.x - l.x, r.x - c.x, 2)
        fuzzyCompare(c.r, 0, 1)
        verify(l.r < -5 && r.r > 5 && l2.r < l.r && r2.r > r.r, "tilted along the wheel")
        for (const d of [mid(1), mid(7)])
            verify(d.y < view.height && d.x > 0 && d.x < view.width, "outer thumbnails inside the window")
    }
}
