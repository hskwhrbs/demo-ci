def add(a, b):
    """两数相加"""
    return a + b


def divide(a, b):
    """两数相除，除数为 0 时抛出 ValueError"""
    if b == 0:
        raise ValueError("除数不能为 0")
    return a / b


if __name__ == "__main__":
    print("add(2, 3) =", add(2, 3))
    print("divide(10, 2) =", divide(10, 2))
