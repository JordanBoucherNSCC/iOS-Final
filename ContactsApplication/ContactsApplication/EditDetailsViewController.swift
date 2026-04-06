//
//  EditDetailsViewController.swift
//  ContactsApplication
//
//  Created by Jordan Boucher on 2026-03-24.
//

import UIKit
import SQLite3

class EditDetailsViewController: UIViewController {

    @IBOutlet weak var txtFName: UITextField!
    @IBOutlet weak var txtLName: UITextField!
    @IBOutlet weak var txtEmail: UITextField!
    @IBOutlet weak var txtAddress: UITextField!
    @IBOutlet weak var txtPhone: UITextField!
    @IBOutlet weak var txtNotes: UITextView!
    @IBOutlet weak var btnSave: UIButton!
    
    // Variable initialization
    var editDetailID: Int = 0
    var editDetailFName: String? = ""
    var editDetailLName: String? = ""
    var editDetailEmail: String? = ""
    var editDetailAddress: String? = ""
    var editDetailPhone: String? = ""
    var editDetailNotes: String? = ""
    
    override func viewDidLoad() {
        super.viewDidLoad()

        txtFName.text = editDetailFName
        txtLName.text = editDetailLName
        txtEmail.text = editDetailEmail
        txtAddress.text = editDetailAddress
        txtPhone.text = editDetailPhone
        txtNotes.text = editDetailNotes
    }
    
    // Remove focus from textboxes when background is tapped
    @IBAction func viewTapped(_ sender: UITapGestureRecognizer) {
        txtFName.resignFirstResponder();
        txtLName.resignFirstResponder();
        txtEmail.resignFirstResponder();
        txtPhone.resignFirstResponder();
        txtAddress.resignFirstResponder();
        txtNotes.resignFirstResponder();
    }
    
    // Save button click / Calls update func after validation
    @IBAction func btnSave_click(_ sender: UIButton) {
        let database = openDatabase()
        
        if (txtFName.text?.isEmpty == true) {
            showAlert(alertMsg: "Please Enter a First Name.")
            return
        } else if (txtLName.text?.isEmpty == true) {
            showAlert(alertMsg: "Please Enter a Last Name.")
            return
        } else if (txtEmail.text?.isEmpty == true) {
            showAlert(alertMsg: "Please Enter an Email.")
            return
        } else if (txtAddress.text?.isEmpty == true) {
            showAlert(alertMsg: "Please Enter an Address.")
            return
        } else if (txtPhone.text?.isEmpty == true) {
            showAlert(alertMsg: "Please Enter a Phone Number.")
            return
        } else if (!isValidEmail(txtEmail.text!)) {
            showAlert(alertMsg: "Please Enter a Valid Email. (Ex. example@hotmail.com)")
            return
        } else if (!isValidPhone(txtPhone.text!)) {
            showAlert(alertMsg: "Please Enter a Valid Phone Number. (Ex. 123-123-1234)")
            return
        } else if (!isEmailUnique(txtEmail.text!, db: database)) {
            showAlert(alertMsg: "Email is Already Set to Another Contact.")
            return
        } else {
            update(db: database)
        }
    }
    
    // Update data in db function
    func update(db: OpaquePointer?) {
        let updateSQL = "UPDATE Contacts SET FirstName = ?, LastName = ?, Email = ?, Address = ?, Phone = ? WHERE ContactID = ?"
        
        var updateQuery: OpaquePointer? = nil
        
        if sqlite3_prepare_v2(db, updateSQL, -1, &updateQuery, nil) == SQLITE_OK {
            sqlite3_bind_text(updateQuery, 1, (txtFName.text! as NSString).utf8String, -1, nil)
            sqlite3_bind_text(updateQuery, 2, (txtLName.text! as NSString).utf8String, -1, nil)
            sqlite3_bind_text(updateQuery, 3, (txtEmail.text! as NSString).utf8String, -1, nil)
            sqlite3_bind_text(updateQuery, 4, (txtAddress.text! as NSString).utf8String, -1, nil)
            sqlite3_bind_text(updateQuery, 5, (txtPhone.text! as NSString).utf8String, -1, nil)
            sqlite3_bind_int(updateQuery, 6, Int32(editDetailID))
            
            if sqlite3_step(updateQuery) == SQLITE_DONE {
                sqlite3_finalize(updateQuery)
                
                let controller = UIAlertController(title: "Save Successful", message: "Contact Updated Successfully!", preferredStyle: .alert)
                
                let btnOk = UIAlertAction(title: "Ok", style: .default) { _ in
                    
                    if let clientDetailVC = self.presentingViewController as? ClientDetailViewController {
                        clientDetailVC.lblFName.text = self.txtFName.text
                        clientDetailVC.lblLName.text = self.txtLName.text
                        clientDetailVC.lblEmail.text = self.txtEmail.text
                        clientDetailVC.lblAddress.text = self.txtAddress.text
                        clientDetailVC.lblPhone.text = self.txtPhone.text
                    }
                    
                    // Send notification to userViewController to reload new data
                    NotificationCenter.default.post(name: NSNotification.Name("ContactUpdated"), object: nil)
                    self.dismiss(animated: true)
                }
                
                // Add action button / present alert
                controller.addAction(btnOk)
                self.present(controller, animated: true)
                
            } else {
                sqlite3_finalize(updateQuery)
                showAlert(alertMsg: "Failed to Save New Contact Info.")
            }
        } else {
            print("Update prepare statement failed.")
            showAlert(alertMsg: "Failed to Save New Contact Info.")
        }
    }
    
    // Check if email is a valid email format
    func isValidEmail(_ email: String) -> Bool {
        let emailRegex = "^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}$"
        return NSPredicate(format: "SELF MATCHES %@", emailRegex).evaluate(with: email)
    }

    // Check if phone is a valid phone format
    func isValidPhone(_ phone: String) -> Bool {
        let phoneRegex = "^[0-9\\-\\(\\)\\s]{7,15}$"
        return NSPredicate(format: "SELF MATCHES %@", phoneRegex).evaluate(with: phone)
    }
    
    // Function to check is email is unique in the db
    func isEmailUnique(_ email: String, db: OpaquePointer?) -> Bool {
        var count: Int32 = 0
        
        if db == nil {
            return false
        } else {
            let querySQL = "SELECT COUNT(*) FROM Contacts WHERE Email = ? AND ContactID != ?"
            var queryStatement: OpaquePointer? = nil
            
            if sqlite3_prepare_v2(db, querySQL, -1, &queryStatement, nil) == SQLITE_OK {
                sqlite3_bind_text(queryStatement, 1, (email as NSString).utf8String, -1, nil)
                sqlite3_bind_int(queryStatement, 2, Int32(editDetailID))
                    
                if sqlite3_step(queryStatement) == SQLITE_ROW {
                    count = sqlite3_column_int(queryStatement, 0)
                } else {
                    print("Could not step through query.")
                }
            } else {
                let errorMsg = String(cString: sqlite3_errmsg(db))
                print("Prepare failed: \(errorMsg)")
            }
            
            if queryStatement != nil {
                sqlite3_finalize(queryStatement)
            }
        }
        
        if count == 0 {
            return true
        } else {
            return false
        }
    }
    
    // Show alert function
    func showAlert(alertMsg: String) {
        let alert = UIAlertController(title: "Errors", message: alertMsg, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        self.present(alert, animated: true)
    }
    
    // Function to open db
    func openDatabase()-> OpaquePointer? {
        let dbFile: String = "ContactsDB"
        let dbExt: String = "db"
        
        let documentsURL = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first
        
        let destURL = documentsURL!.appendingPathComponent(dbFile).appendingPathExtension(dbExt)
        
        if (FileManager.default.fileExists(atPath: destURL.path()) == false) {
            let bundle = Bundle.main
            let DBURL = bundle.url(forResource: dbFile, withExtension: dbExt)
            
            if (FileManager.default.fileExists(atPath: (DBURL?.path())!) == true) {
                do {
                    try FileManager.default.copyItem(atPath: (DBURL?.path())!, toPath: destURL.path())
                } catch {
                    print("Cannot copy file.")
                }
            } else {
                print("DB already Exists.")
            }
        }
        
        var db: OpaquePointer? = nil
        if (sqlite3_open(destURL.path(), &db) != SQLITE_OK){
            debugPrint("can't open database")
            return nil
        } else {
            debugPrint("success")
            return db
        }
    }
    
}
