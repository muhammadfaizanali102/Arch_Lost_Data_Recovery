# Lost Data Retrieval (Digital Forensics)

[LinkedIn](www.linkedin.com/in/muhammadfaizan-ali-466559446) ([image](https://img.shields.io/badge/LinkedIn-Muhammad%20Faizan%20Ali-0A66C2?style=flat&logo=linkedin&logoColor=white)) [GitHub](https://github.com/muhammadfaizanali102) ([image](https://img.shields.io/badge/GitHub-muhammadfaizanali102-181717?style=flat&logo=github&logoColor=white))

*Simulating accidental file deletion and recovering data in a safe test environment using file-system recovery and file carving techniques.*

|                 |                                                            |
| --------------- | ---------------------------------------------------------- |
| **Project**     | Task 3: Lost Data Retrieval                                |
| **Internship**  | Cyber Security Internship                                  |
| **Environment** | Kali Linux                                                 |
| **File System** | FAT32                                                      |
| **Disk Image**  | 48 MB                                                      |
| **Tools**       | The Sleuth Kit · PhotoRec · Foremost · dosfstools · mtools |
| **Author**      | Muhammad Faizan Ali                                        |
| **Category**    | Digital Forensics · Data Recovery                          |

This project simulates accidental data loss and recovers deleted files from a disposable FAT32 disk image. Six sample files were added to the image, deleted, and recovered using three forensic recovery tools. The recovered files were verified against their original MD5 checksums.

---

## Why Deleted Files Can Be Recovered

Deleting a file does not always immediately erase its contents. The file system may mark its directory entry as deleted and release the storage clusters. The original data can remain on the disk until that space is overwritten.

**Important**

The most important step after data loss is to **stop using the affected device immediately** so the deleted data is not overwritten. Always work from a forensic image whenever possible, rather than directly on the original storage device.

---

## The Lab, Step by Step

**1 & 2 — Create a FAT32 image and add six sample files**

The project used a 48 MB FAT32 disk image containing two JPEG images, one PDF, two text files, and one CSV file. Original MD5 hashes were recorded before deletion.

![Original files and hashes](Screenshots/Screenshot%202026-12-20%20195227.png)

![Disk image](Screenshots/Screenshot%202026-12-20%20195527.png)

**3 — Simulate accidental deletion**

All six sample files were deleted from the disk image. The directory was checked to confirm that no files remained visible.

![After deletion](Screenshots/Screenshot%202026-12-20%20195707.png)

**4 — Recover with The Sleuth Kit**

The `fls` command identified deleted file entries, and `tsk_recover` recovered all six files from the FAT32 image.

![Deleted file entries](Screenshots/Screenshot%202026-12-20%20195753.png)

![Sleuth Kit recovery](Screenshots/Screenshot%202026-12-20%20195833.png)

**5 — File carving with PhotoRec**

PhotoRec scanned the disk image and recovered two JPEG images and one PDF document.

![PhotoRec recovery](Screenshots/Screenshot%202026-12-20%20200003.png)

**6 — File carving with Foremost**

Foremost recovered two JPEG images and one PDF document using file signatures.

![Foremost recovery](Screenshots/Screenshot%202026-12-20%20200054.png)

**7 — Verify integrity**

MD5 checksums were calculated for the recovered files and compared with the original checksums. All recovered files matched their original hashes.

![MD5 integrity verification](Screenshots/Screenshot%202026-12-20%20200153.png)

---

## Results

| **File** | **Type** | **Sleuth Kit** | **PhotoRec** | **Foremost** |
|---|---|---|---|---|
| data_lost_corrupted.jpg | JPEG | Recovered | Recovered | Recovered |
| data_lost_disk_failure.jpg | JPEG | Recovered | Recovered | Recovered |
| project.pdf | PDF | Recovered | Recovered | Recovered |
| project_notes.txt | Text | Recovered | Not recovered | Not recovered |
| budget.csv | CSV | Recovered | Not recovered | Not recovered |
| meeting_minutes.txt | Text | Recovered | Not recovered | Not recovered |

The Sleuth Kit recovered all six files because the FAT32 file-system metadata was available. PhotoRec and Foremost recovered the three files with recognisable file signatures: two JPEG images and one PDF document.

All recovered files passed MD5 verification.

### Recovery Summary

| **Recovery Tool** | **Files Recovered** | **MD5 Verification** |
|---|---:|---|
| The Sleuth Kit | 6 of 6 | All matched |
| PhotoRec | 3 of 6 | All matched |
| Foremost | 3 of 6 | All matched |

---

## Two Recovery Approaches

| **Approach** | **Tools** | **Keeps names?** | **Main Purpose** |
|---|---|---|---|
| File-system recovery | The Sleuth Kit | Usually yes | Uses file-system metadata to recover deleted files |
| File carving | PhotoRec, Foremost | No | Scans raw disk data for known file signatures |

File-system recovery is useful when file-system metadata is available. File carving is useful when file-system metadata is missing or damaged, although it may not recover every file type.

---

## Reproduce It

Install the required tools on Kali Linux:

```bash
sudo apt update
sudo apt install sleuthkit testdisk foremost dosfstools mtools -y
```

Navigate to the project directory:

```bash
cd /root/Task3_Lost_Data_Recovery
```

The lab workflow uses the following commands:

```bash
# List deleted entries
fls -r -d lab/usb.img

# Recover files using The Sleuth Kit
tsk_recover -e lab/usb.img recovered/sleuthkit

# Recover files using PhotoRec
photorec lab/usb.img

# Recover files using Foremost
foremost -v -i lab/usb.img -o recovered/foremost

# Verify recovered file hashes
md5sum recovered/sleuthkit/*
```

The disk image is excluded from the Git repository using `.gitignore`. Create your own test image and sample files before reproducing the recovery workflow.

---

## Repository Structure

```text
Task3_Lost_Data_Recovery/
├── README.md
├── .gitignore
├── lab/
│   └── usb.img                 # Local test image, excluded from Git
├── sample_files/
│   ├── data_lost_corrupted.jpg
│   ├── data_lost_disk_failure.jpg
│   ├── project.pdf
│   ├── project_notes.txt
│   ├── budget.csv
│   ├── meeting_minutes.txt
│   └── original_md5.txt
├── recovered/
│   ├── sleuthkit/
│   ├── photorec/
│   └── foremost/
├── Screenshots/
├── report/
├── recovered_md5.txt
├── photorec_md5.txt
└── foremost_md5.txt
```

---

## Ethical Note

This exercise was performed using a disposable disk image and sample files in a controlled test environment. Data recovery should only be performed on devices you own or are authorised to examine. Deleting a sensitive file does not guarantee secure erasure. Encryption or appropriate secure-wiping methods are needed to protect sensitive data.
