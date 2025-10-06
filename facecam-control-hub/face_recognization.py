import cv2
import numpy as np
import os
import mysql.connector
from datetime import datetime
import tkinter as tk
from tkinter import messagebox
from PIL import Image, ImageTk
import threading
import time

class FaceRecognitionSystem:
    def __init__(self):
        # Initialize face recognition
        self.face_cascade = cv2.CascadeClassifier('haarcascade_frontalface_default.xml')

        # Initialize face recognizer
        try:
            self.recognizer = cv2.face.LBPHFaceRecognizer_create()
            if os.path.exists('classifier.xml'):
                self.recognizer.read('classifier.xml')
        except:
            self.recognizer = None

        # Database connection
        self.db_connection = None
        self.connect_database()

        # Demo student database (works without MySQL)
        self.demo_students = {
            1: {"name": "John Doe", "roll_no": "CS001", "class": "Computer Science"},
            2: {"name": "Jane Smith", "roll_no": "CS002", "class": "Computer Science"},
            3: {"name": "Bob Johnson", "roll_no": "IT001", "class": "Information Technology"},
            4: {"name": "Alice Brown", "roll_no": "IT002", "class": "Information Technology"},
            5: {"name": "Charlie Wilson", "roll_no": "ME001", "class": "Mechanical Engineering"}
        }

        # GUI elements
        self.root = None
        self.video_label = None
        self.cap = None
        self.is_running = False

    def connect_database(self):
        try:
            self.db_connection = mysql.connector.connect(
                host="localhost",
                user="root",
                password="",
                database="face_recognition_db"
            )
            print("Database connected successfully")
        except mysql.connector.Error as err:
            print(f"Database connection error: {err}")
            print("Running in DEMO mode without database")
            self.db_connection = None

    def create_database_tables(self):
        if not self.db_connection:
            return

        cursor = self.db_connection.cursor()

        # Create students table
        cursor.execute('''
            CREATE TABLE IF NOT EXISTS students (
                id INT PRIMARY KEY,
                name VARCHAR(100),
                roll_no VARCHAR(20),
                class VARCHAR(50)
            )
        ''')

        # Create attendance table
        cursor.execute('''
            CREATE TABLE IF NOT EXISTS attendance (
                id INT AUTO_INCREMENT PRIMARY KEY,
                student_id INT,
                name VARCHAR(100),
                date DATE,
                time TIME,
                status VARCHAR(20),
                FOREIGN KEY (student_id) REFERENCES students(id)
            )
        ''')

        self.db_connection.commit()
        cursor.close()

    def detect_faces(self, frame):
        gray = cv2.cvtColor(frame, cv2.COLOR_BGR2GRAY)
        faces = self.face_cascade.detectMultiScale(gray, 1.3, 5)

        for (x, y, w, h) in faces:
            cv2.rectangle(frame, (x, y), (x+w, y+h), (255, 0, 0), 2)

            # Recognize face if recognizer is available
            if self.recognizer:
                face_roi = gray[y:y+h, x:x+w]
                face_roi = cv2.resize(face_roi, (100, 100))

                try:
                    id, confidence = self.recognizer.predict(face_roi)

                    if confidence < 70:  # Confidence threshold
                        # Get student info from database
                        student_info = self.get_student_info(id)
                        if student_info:
                            name = student_info[1]
                            cv2.putText(frame, f"ID: {id} - {name}", (x, y-10),
                                      cv2.FONT_HERSHEY_SIMPLEX, 0.8, (255, 255, 255), 2)

                            # Mark attendance
                            self.mark_attendance(id, name)
                        else:
                            cv2.putText(frame, f"Unknown ID: {id}", (x, y-10),
                                      cv2.FONT_HERSHEY_SIMPLEX, 0.8, (0, 0, 255), 2)
                    else:
                        cv2.putText(frame, "Unknown", (x, y-10),
                                  cv2.FONT_HERSHEY_SIMPLEX, 0.8, (0, 0, 255), 2)
                except:
                    cv2.putText(frame, "Recognition Error", (x, y-10),
                              cv2.FONT_HERSHEY_SIMPLEX, 0.8, (0, 0, 255), 2)

        return frame

    def get_student_info(self, student_id):
        if self.db_connection:
            # Use MySQL database
            cursor = self.db_connection.cursor()
            cursor.execute("SELECT * FROM students WHERE id = %s", (student_id,))
            result = cursor.fetchone()
            cursor.close()
            return result
        else:
            # Use demo database
            if student_id in self.demo_students:
                student = self.demo_students[student_id]
                return (student_id, student["name"], student["roll_no"], student["class"])
            return None

    def mark_attendance(self, student_id, name):
        current_date = datetime.now().date()
        current_time = datetime.now().time()

        if self.db_connection:
            # Use MySQL database
            cursor = self.db_connection.cursor()

            # Check if attendance already marked for today
            cursor.execute("""
                SELECT * FROM attendance
                WHERE student_id = %s AND date = %s
            """, (student_id, current_date))

            if not cursor.fetchone():
                # Mark attendance
                cursor.execute("""
                    INSERT INTO attendance (student_id, name, date, time, status)
                    VALUES (%s, %s, %s, %s, %s)
                """, (student_id, name, current_date, current_time, "Present"))

                self.db_connection.commit()
                print(f"Attendance marked for {name} (ID: {student_id})")

            cursor.close()
        else:
            # Demo mode - just print attendance
            print(f"[DEMO MODE] Attendance marked for {name} (ID: {student_id}) at {current_time}")

    def start_camera(self):
        self.cap = cv2.VideoCapture(0)
        self.is_running = True

        while self.is_running:
            ret, frame = self.cap.read()
            if ret:
                frame = self.detect_faces(frame)

                # Convert to RGB for tkinter
                frame_rgb = cv2.cvtColor(frame, cv2.COLOR_BGR2RGB)
                img = Image.fromarray(frame_rgb)
                img = img.resize((640, 480))
                imgtk = ImageTk.PhotoImage(image=img)

                # Update GUI
                if self.video_label:
                    self.video_label.imgtk = imgtk
                    self.video_label.configure(image=imgtk)

            time.sleep(0.1)

        if self.cap:
            self.cap.release()

    def stop_camera(self):
        self.is_running = False
        if self.cap:
            self.cap.release()

    def create_gui(self):
        self.root = tk.Tk()
        self.root.title("Face Recognition Attendance System")
        self.root.geometry("800x600")

        # Title
        title_label = tk.Label(self.root, text="Face Recognition Attendance System",
                              font=("Arial", 16, "bold"))
        title_label.pack(pady=10)

        # Video frame
        video_frame = tk.Frame(self.root, bg="black")
        video_frame.pack(pady=10)

        self.video_label = tk.Label(video_frame)
        self.video_label.pack()

        # Control buttons
        button_frame = tk.Frame(self.root)
        button_frame.pack(pady=20)

        start_btn = tk.Button(button_frame, text="Start Recognition",
                             command=self.start_recognition_thread,
                             bg="green", fg="white", font=("Arial", 12))
        start_btn.pack(side=tk.LEFT, padx=10)

        stop_btn = tk.Button(button_frame, text="Stop Recognition",
                            command=self.stop_camera,
                            bg="red", fg="white", font=("Arial", 12))
        stop_btn.pack(side=tk.LEFT, padx=10)

        train_btn = tk.Button(button_frame, text="Train Model",
                             command=self.train_model,
                             bg="blue", fg="white", font=("Arial", 12))
        train_btn.pack(side=tk.LEFT, padx=10)

        # Status label
        self.status_label = tk.Label(self.root, text="Status: Ready",
                                    font=("Arial", 10))
        self.status_label.pack(pady=10)

    def start_recognition_thread(self):
        if not self.is_running:
            recognition_thread = threading.Thread(target=self.start_camera)
            recognition_thread.daemon = True
            recognition_thread.start()
            self.status_label.config(text="Status: Recognition Active")

    def train_model(self):
        # Import train module
        try:
            import train
            train.train_model()
            # Reload recognizer
            if os.path.exists('classifier.xml'):
                self.recognizer.read('classifier.xml')
            messagebox.showinfo("Success", "Model trained successfully!")
        except Exception as e:
            messagebox.showerror("Error", f"Training failed: {str(e)}")

    def run(self):
        self.create_gui()
        self.create_database_tables()
        self.root.mainloop()

if __name__ == "__main__":
    system = FaceRecognitionSystem()
    system.run()