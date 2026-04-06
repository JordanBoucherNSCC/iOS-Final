//
//  FormViewController.swift
//  ContactsApplication
//
//  Created by Jordan Boucher on 2026-03-23.
//

import UIKit
import SQLite3
import Foundation

class FormViewController: UIViewController {

    @IBOutlet weak var txtFirstName: UITextField!
    @IBOutlet weak var txtLastName: UITextField!
    @IBOutlet weak var txtEmail: UITextField!
    @IBOutlet weak var txtAddress: UITextField!
    @IBOutlet weak var txtPhone: UITextField!
    @IBOutlet weak var txtNotes: UITextView!
    @IBOutlet weak var btnSave: UIButton!
    
    var contactList: [contact] = []
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        if let db = openDatabase() {
            contactList = readDB(db: db)
        }
        
    }
    
    // Remove focus from textboxes when background is tapped
    @IBAction func viewTapped(_ sender: UITapGestureRecognizer) {
        txtFirstName.resignFirstResponder();
        txtLastName.resignFirstResponder();
        txtEmail.resignFirstResponder();
        txtPhone.resignFirstResponder();
        txtAddress.resignFirstResponder();
        txtNotes.resignFirstResponder();
    }
    
    // Save button clicked
    @IBAction func btnSave_click(_ sender: UIButton) {
        let database = openDatabase()
        
        if (txtFirstName.text?.isEmpty == true) {
            showAlert(alertMsg: "Please Enter a First Name.")
            return
        } else if (txtLastName.text?.isEmpty == true) {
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
            // Insert form data into db as new contact
            insert(FirstName: txtFirstName.text!, LastName: txtLastName.text!, Email: txtEmail.text!, Address: txtAddress.text!, Phone: txtPhone.text!, Notes: txtNotes.text!, db: database)
        }
    }
    
    // Show alert function
    func showAlert(alertMsg: String) {
        let alert = UIAlertController(title: "Errors", message: alertMsg, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        self.present(alert, animated: true)
    }
    
    // Function to check if email is valid
    func isValidEmail(_ email: String) -> Bool {
        let emailRegex = "^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}$"
        return NSPredicate(format: "SELF MATCHES %@", emailRegex).evaluate(with: email)
    }

    // Function to check if phone # is valid
    func isValidPhone(_ phone: String) -> Bool {
        let phoneRegex = "^[0-9\\-\\(\\)\\s]{7,15}$"
        return NSPredicate(format: "SELF MATCHES %@", phoneRegex).evaluate(with: phone)
    }
    
    // Function to check database for already existing email
    func isEmailUnique(_ email: String, db: OpaquePointer?) -> Bool {
        var count: Int32 = 0
        
        if db == nil {
            return false
        } else {
            let querySQL = "SELECT COUNT(*) FROM Contacts WHERE Email = ?"
            var queryStatement: OpaquePointer? = nil
            
            if sqlite3_prepare_v2(db, querySQL, -1, &queryStatement, nil) == SQLITE_OK {
                if sqlite3_bind_text(queryStatement, 1, (email as NSString).utf8String, -1, nil) == SQLITE_OK {
                    if sqlite3_step(queryStatement) == SQLITE_ROW {
                        count = sqlite3_column_int(queryStatement, 0)
                    } else {
                        print("Could not step through query.")
                    }
                } else {
                    print("Could not bind email to query.")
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
    
    // Function to open database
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
    
    // Function to read db data
    func readDB(db: OpaquePointer) -> [contact] {
        let selectSQL = "SELECT * FROM Contacts"
        var selectQuery: OpaquePointer? = nil
        var contactList:[contact] = []
        if (sqlite3_prepare_v2(db, selectSQL, -1, &selectQuery, nil) == SQLITE_OK){
            while (sqlite3_step(selectQuery) == SQLITE_ROW){
                let ContactID = sqlite3_column_int(selectQuery, 0)
                let FirstName = String(describing: String(cString: sqlite3_column_text(selectQuery, 1)))
                let LastName = String(describing: String(cString: sqlite3_column_text(selectQuery, 2)))
                let Email = String(describing: String(cString: sqlite3_column_text(selectQuery, 3)))
                let Address = String(describing: String(cString: sqlite3_column_text(selectQuery, 4)))
                let Phone = String(describing: String(cString: sqlite3_column_text(selectQuery, 5)))
                let Notes = String(describing: String(cString: sqlite3_column_text(selectQuery, 6)))
                contactList.append(contact(ContactID: Int(ContactID),FirstName: FirstName, LastName: LastName, Email: Email, Address: Address, Phone: Phone, Notes: Notes))
            }
        } else {
            print("sql statement could not be prepared")
        }
        sqlite3_finalize(selectQuery)
        return contactList
    }
    
    // Insert function / insert new contact data into database
    func insert(FirstName: String, LastName: String, Email: String, Address: String, Phone: String, Notes: String, db: OpaquePointer?){
        let insertSQL = "INSERT INTO Contacts(FirstName, LastName, Email, Address, Phone, Notes) VALUES (?,?,?,?,?,?)"
        var insertMsg = ""
        var insertQuery: OpaquePointer? = nil
        if(sqlite3_prepare_v2(db, insertSQL, -1, &insertQuery, nil) == SQLITE_OK) {
            sqlite3_bind_text(insertQuery, 1, (FirstName as NSString).utf8String, -1, nil)
            sqlite3_bind_text(insertQuery, 2, (LastName as NSString).utf8String, -1, nil)
            sqlite3_bind_text(insertQuery, 3, (Email as NSString).utf8String, -1, nil)
            sqlite3_bind_text(insertQuery, 4, (Address as NSString).utf8String, -1, nil)
            sqlite3_bind_text(insertQuery, 5, (Phone as NSString).utf8String, -1, nil)
            sqlite3_bind_text(insertQuery, 6, (Notes as NSString).utf8String, -1, nil)
            
            if (sqlite3_step(insertQuery) == SQLITE_DONE){
                print("success")
                insertMsg = "Insert Successful"
            } else {
                insertMsg = "Insert Failed"
                print("Insert Failed")
            }
        } else {
            print("INSERT statement could not be prepared.")
        }
        
        sqlite3_finalize(insertQuery)
        
        let controller = UIAlertController(title: "Insert", message: insertMsg, preferredStyle: .alert)
        let actionButton = UIAlertAction(title: "Ok", style: .default)
        controller.addAction(actionButton)
        self.present(controller, animated: true)
        txtFirstName.text = ""
        txtLastName.text = ""
        txtEmail.text = ""
        txtAddress.text = ""
        txtPhone.text = ""
        txtNotes.text = ""
    }
    
    // Contact class
    class contact {
        var ContactID: Int
        var FirstName: String
        var LastName: String
        var Email: String
        var Address: String
        var Phone: String
        var Notes: String
        
        init(ContactID: Int,FirstName: String, LastName: String, Email: String, Address: String, Phone: String, Notes: String) {
            self.ContactID = ContactID
            self.FirstName = FirstName
            self.LastName = LastName
            self.Email = Email
            self.Address = Address
            self.Phone = Phone
            self.Notes = Notes
        }
    }

}
