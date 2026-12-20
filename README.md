
# Lost Data Retrieval (Digital Forensics)

Simulating accidental file deletion and recovering deleted files in a safe test environment using file-system recovery and file carving techniques.

| Detail | Information |
|---|---|
| Project | Task 3: Lost Data Retrieval |
| Internship | Cyber Security Internship |
| Environment | Kali Linux |
| File System | FAT32 |
| Disk Image | 48 MB |
| Tools | The Sleuth Kit, PhotoRec, Foremost, mtools |
| Verification | MD5 Checksums |
| Author | Muhammad Faizan Ali |
| Category | Digital Forensics, Data Recovery |

This project demonstrates how deleted files can be recovered from a FAT32 disk image. Six sample files were copied into a test image, deleted, and recovered using three digital forensics tools. The recovered files were verified against their original MD5 hashes.

---

## Why Deleted Files Can Be Recovered

Deleting a file does not always immediately erase its contents. The file system may mark its directory entry as deleted and release the storage clusters for reuse. Until that space is overwritten, recovery tools may be able to retrieve the original data.

**Important:** After accidental data loss, stop using the affected device immediately. Work from a forensic image whenever possible rather than directly on the original storage device.

---

## The Lab, Step by Step

### 1. Create a FAT32 Disk Image

A 48 MB disk image was created and formatted with the FAT32 file system using Kali Linux.

![Disk Image](Screenshots/Screenshot%202026-12-20%20195527.png)

### 2. Add Six Sample Files

The following sample files were copied into the disk image:

- `data_lost_corrupted.jpg`
- `data_lost_disk_failure.jpg`
- `project.pdf`
- `project_notes.txt`
- `budget.csv`
- `meeting_minutes.txt`

Original MD5 hashes were recorded before deletion.

![Original Files and Hashes](Screenshots/Screenshot%202026-12-20%20195227.png)

### 3. Simulate Accidental Deletion

All six files were deleted from the FAT32 image. The image directory was checked to confirm that it no longer displayed any files.

![Deleted Files](Screenshots/Screenshot%202026-12-20%20195707.png)

### 4. Recover Files with The Sleuth Kit

The `fls` command was used to identify deleted directory entries. The `tsk_recover` command was then used to recover the deleted files.

![Deleted Entries](Screenshots/Screenshot%202026-12-20%20195753.png)

![Sleuth Kit Recovery](Screenshots/Screenshot%202026-12-20%20195833.png)

### 5. File Carving with PhotoRec

PhotoRec scanned the disk image and recovered three files: two JPEG images and one PDF document.

![PhotoRec Recovery](Screenshots/Screenshot%202026-12-20%20200003.png)

### 6. File Carving with Foremost

Foremost performed file carving and recovered two JPEG images and one PDF document.

![Foremost Recovery](Screenshots/Screenshot%202026-12-20%20200054.png)

### 7. Verify Recovered Files

MD5 checksums were calculated and compared with the original files to verify data integrity.

![MD5 Verification](Screenshots/Screenshot%202026-12-20%20200153.png)

---

## Recovery Results

| File | Type | Sleuth Kit | PhotoRec | Foremost |
|---|---|---|---|---|
| `data_lost_corrupted.jpg` | JPEG | Recovered | Recovered | Recovered |
| `data_lost_disk_failure.jpg` | JPEG | Recovered | Recovered | Recovered |
| `project.pdf` | PDF | Recovered | Recovered | Recovered |
| `project_notes.txt` | Text | Recovered | Not recovered | Not recovered |
| `budget.csv` | CSV | Recovered | Not recovered | Not recovered |
| `meeting_minutes.txt` | Text | Recovered | Not recovered | Not recovered |

### Recovery Summary

| Recovery Tool | Files Recovered | MD5 Results |
|---|---:|---|
| The Sleuth Kit | 6 of 6 | All matched |
| PhotoRec | 3 of 6 | All matched |
| Foremost | 3 of 6 | All matched |

The Sleuth Kit recovered all six files because the FAT32 file-system metadata was still available. PhotoRec and Foremost recovered the two JPEG images and PDF using file signatures, but did not recover the text and CSV files.

All recovered files passed MD5 verification.

---

## Two Recovery Approaches

| Approach | Tools | Preserves Original Names? | Main Purpose |
|---|---|---|---|
| File-System Recovery | The Sleuth Kit | Usually yes | Uses file-system metadata to recover deleted files |
| File Carving | PhotoRec, Foremost | No | Searches raw data for known file signatures |

File-system recovery is useful when file-system metadata is available. File carving is useful when metadata is missing or damaged, but it may not recover every file type.

---

## Tools and Technologies

- **Kali Linux:** Forensic testing environment.
- **The Sleuth Kit:** File-system investigation and deleted-file recovery.
- **PhotoRec:** File carving and recovery.
- **Foremost:** File carving based on file signatures.
- **mtools:** File operations on the FAT32 disk image.
- **MD5:** Integrity verification of recovered files.

## Repository Structure

```text
Task3_Lost_Data_Recovery/
├── README.md
├── .gitignore
├── lab/
│   └── usb.img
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

The disk image and PhotoRec session file are excluded from Git using `.gitignore`.

---

## Ethical Note

This project was performed in a controlled test environment using a disposable disk image and sample files. Data recovery should only be performed on storage devices that you own or are authorised to examine.

Deleting a file does not guarantee that its contents are securely erased. Sensitive data should be protected through encryption or appropriate secure-erasure methods.
