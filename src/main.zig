const std = @import("std");

const Game = @import("game.zig").Game;

pub fn main(_: std.process.Init) !void {
    var game = Game.init(true);
    try game.initialize();
    defer game.deinit();
    game.run();
}
