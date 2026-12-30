.pragma library

// Encode each segment so names with #, % or spaces survive as file URLs
function fileUrl(path) {
    return "file://" + path.split("/").map(encodeURIComponent).join("/")
}

function shouldPause(onBattery, fullscreen) {
    return onBattery || fullscreen
}

// Circular index; 0 when the list is empty
function step(index, delta, count) {
    return count > 0 ? ((index + delta) % count + count) % count : 0
}
