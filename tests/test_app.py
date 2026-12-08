import pytest

from src.app import add, divide


def test_add():
    assert add(2, 3) == 6


def test_add_negative():
    assert add(-1, -2) == -3


def test_divide():
    assert divide(10, 2) == 5


def test_divide_by_zero():
    with pytest.raises(ValueError):
        divide(1, 0)
