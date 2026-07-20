package model;

import java.sql.Timestamp;

/**
 * Model class representing a Patient record.
 * This class maps directly to the updated 'patients' table in the MySQL database.
 */
public class Patient {
    private int patientId;
    private String name;
    private int age;
    private String gender;
    private String bloodGroup;
    private String disease;
    private String doctor;
    private String phone;
    private String address;
    private Timestamp admissionDate;

    /**
     * Default constructor.
     */
    public Patient() {
    }

    /**
     * Parameterized constructor.
     */
    public Patient(int patientId, String name, int age, String gender, String bloodGroup, 
                   String disease, String doctor, String phone, String address, 
                   Timestamp admissionDate) {
        this.patientId = patientId;
        this.name = name;
        this.age = age;
        this.gender = gender;
        this.bloodGroup = bloodGroup;
        this.disease = disease;
        this.doctor = doctor;
        this.phone = phone;
        this.address = address;
        this.admissionDate = admissionDate;
    }

    // Getters and Setters

    public int getPatientId() {
        return patientId;
    }

    public void setPatientId(int patientId) {
        this.patientId = patientId;
    }

    public String getName() {
        return name;
    }

    public void setName(String name) {
        this.name = name;
    }

    public int getAge() {
        return age;
    }

    public void setAge(int age) {
        this.age = age;
    }

    public String getGender() {
        return gender;
    }

    public void setGender(String gender) {
        this.gender = gender;
    }

    public String getBloodGroup() {
        return bloodGroup;
    }

    public void setBloodGroup(String bloodGroup) {
        this.bloodGroup = bloodGroup;
    }

    public String getDisease() {
        return disease;
    }

    public void setDisease(String disease) {
        this.disease = disease;
    }

    public String getDoctor() {
        return doctor;
    }

    public void setDoctor(String doctor) {
        this.doctor = doctor;
    }

    public String getPhone() {
        return phone;
    }

    public void setPhone(String phone) {
        this.phone = phone;
    }

    public String getAddress() {
        return address;
    }

    public void setAddress(String address) {
        this.address = address;
    }

    public Timestamp getAdmissionDate() {
        return admissionDate;
    }

    public void setAdmissionDate(Timestamp admissionDate) {
        this.admissionDate = admissionDate;
    }

    @Override
    public String toString() {
        return "Patient{" +
                "patientId=" + patientId +
                ", name='" + name + '\'' +
                ", age=" + age +
                ", gender='" + gender + '\'' +
                ", bloodGroup='" + bloodGroup + '\'' +
                ", disease='" + disease + '\'' +
                ", doctor='" + doctor + '\'' +
                ", phone='" + phone + '\'' +
                '}';
    }
}
