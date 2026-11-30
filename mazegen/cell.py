"""Represent the cells and walls used to construct a maze."""

from dataclasses import dataclass, field

NORTH, EAST, SOUTH, WEST = "N", "E", "S", "W"

OPPOSITE = {NORTH: SOUTH, SOUTH: NORTH, EAST: WEST, WEST: EAST}
DELTA = {NORTH: (0, -1), SOUTH: (0, 1), EAST: (1, 0), WEST: (-1, 0)}


@dataclass
class Cell:
    """Store the state of one coordinate in a maze grid."""

    x: int
    y: int
    walls: dict[str, bool] = field(
        default_factory=lambda:
        {
            NORTH: True,
            EAST: True,
            SOUTH: True,
            WEST: True
        }
    )
    visited: bool = False
    is_stamped: bool = False

    def has_wall(self, direction: str) -> bool:
        """Return whether the wall in the given direction is present."""
        return self.walls[direction]

    def remove_wall(self, direction: str) -> None:
        """Remove the wall in the given direction."""
        self.walls[direction] = False

    def add_wall(self, direction: str) -> None:
        """Add the wall in the given direction."""
        self.walls[direction] = True

    def wall_count(self) -> int:
        """Return the number of walls surrounding this cell."""
        return sum(self.walls.values())

    def is_fully_closed(self) -> bool:
        """Return whether all walls around this cell are present."""
        return all(self.walls.values())

    def is_dead_end(self) -> bool:
        """Return whether this cell is an un-stamped dead end."""
        return not self.is_stamped and self.wall_count() == 3
