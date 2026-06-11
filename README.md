# 🚀 Dynamic SQL Data Synchronization Functions

## 📖 Overview

This repository contains reusable **Dynamic SQL** functions for **SQL Server** that automate data synchronization between source and destination tables. The functions are designed for **ETL processes** and **SQL Server Agent jobs**, providing flexible and maintainable solutions for dynamic **INSERT** and **UPDATE** operations.

---

## ✨ Features

- 🔄 Dynamic **INSERT** and **UPDATE** operations
- 🤖 Compatible with **SQL Server Agent** jobs
- 📊 Supports ETL and data synchronization workflows
- 🛠️ Reusable across multiple tables and databases
- ⚡ Reduces manual query maintenance
- 🔍 Supports dynamic schema detection

---

## 📂 Included Functions

### 🟢 Full Column Synchronization

Performs **INSERT** and **UPDATE** operations using **all columns** in the source and destination tables.

#### ✅ Best for
- Tables with identical schemas
- Full data synchronization
- Fixed database structures

---

### 🔵 Schema-Aware Synchronization

Automatically detects available columns in the source table and generates dynamic **INSERT** and **UPDATE** statements using only those columns.

#### ✅ Advantages
- Handles schema changes automatically
- Prevents missing-column errors
- More flexible for evolving databases
- Easier maintenance

---

## 💡 Use Cases

- 📦 ETL Pipelines
- 🏢 Data Warehouse Loading
- 🤖 SQL Server Agent Jobs
- 🔄 Database Synchronization
- 📈 Incremental Data Loading
- 🛢️ Automated Data Migration

---

## 🛠️ Requirements

- Microsoft SQL Server
- Dynamic SQL support
- Source and destination table access
- Appropriate database permissions

---

## 📜 License

This project is intended for **database automation**, **ETL workflows**, and **educational purposes**.
