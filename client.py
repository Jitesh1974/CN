import socket
import threading
import os


def receive(sock):
    while True:
        data = sock.recv(1024).decode()
        if not data or data.lower() == 'exit':
            print("\nServer disconnected.")
            os._exit(0)
        print(f"\nFrom server: {data}")


def start_client():
    client_socket = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
    client_socket.connect(('127.0.0.1', 5000))
    print("Connected to server. Type 'exit' to quit.")

    # receive in the background, send in the main thread
    threading.Thread(target=receive, args=(client_socket,), daemon=True).start()

    while True:
        message = input()
        client_socket.send(message.encode())
        if message.lower() == 'exit':
            break

    client_socket.close()


if __name__ == '__main__':
    start_client()
