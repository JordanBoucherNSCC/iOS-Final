//
//  ClientDetailViewController.swift
//  ContactsApplication
//
//  Created by Jordan Boucher on 2026-03-24.
//

import UIKit
import SQLite3

class ClientDetailViewController: UIViewController {

    @IBOutlet weak var lblFName: UILabel!
    @IBOutlet weak var lblLName: UILabel!
    @IBOutlet weak var lblEmail: UILabel!
    @IBOutlet weak var lblAddress: UILabel!
    @IBOutlet weak var lblPhone: UILabel!
    @IBOutlet weak var txtNotes: UITextView!
    @IBOutlet weak var btnSaveNotes: UIButton!
    @IBOutlet weak var btnClose: UIButton!
    @IBOutlet weak var btnEdit: UIButton!
    @IBOutlet weak var btnDelete: UIButton!
    
    // Variable initialization
    var clientDetailID: Int = 0
    var clientDetailFName: String? = ""
    var clientDetailLName: String? = ""
    var clientDetailEmail: String? = ""
    var clientDetailAddress: String? = ""
    var clientDetailPhone: String? = ""
    var clientDetailNotes: String? = ""
    
    override func viewDidLoad() {
        super.viewDidLoad()

        lblFName.text = clientDetailFName
        lblLName.text = clientDetailLName
        lblEmail.text = clientDetailEmail
        lblAddress.text = clientDetailAddress
        lblPhone.text = clientDetailPhone
        txtNotes.text = clientDetailNotes
    }
    
    // Remove focus from textboxes when background is tapped
    @IBAction func viewTapped(_ sender: UITapGestureRecognizer) {
        txtNotes.resignFirstResponder();
    }
    
    // Close button clicked
    @IBAction func btnClose_click(_ sender: UIButton) {
        self.dismiss(animated: true)
    }
    
    // Save Notes button clicked
    @IBAction func btnSaveNotes_click(_ sender: UIButton) {
        let database = openDatabase()
        saveNotes(db: database)
        
        // Send notification to userViewController to reload new data
        NotificationCenter.default.post(name: NSNotification.Name("ContactUpdated"), object: nil)
    }
    
    // Function to update / save new notes in db
    func saveNotes(db: OpaquePointer?) {
        let updateSQL = "UPDATE Contacts SET Notes = ? WHERE ContactID = ?"
        var updateQuery: OpaquePointer? = nil
        
        if sqlite3_prepare_v2(db, updateSQL, -1, &updateQuery, nil) == SQLITE_OK {
            
            sqlite3_bind_text(updateQuery, 1, (txtNotes.text! as NSString).utf8String, -1, nil)
            sqlite3_bind_int(updateQuery, 2, Int32(clientDetailID))
            
            if sqlite3_step(updateQuery) == SQLITE_DONE {
                
                sqlite3_finalize(updateQuery)
                
                let controller = UIAlertController(title: "Save Successful", message: "Notes Updated.", preferredStyle: .alert)
                
                controller.addAction(UIAlertAction(title: "Ok", style: .default))
                
                self.present(controller, animated: true)
                
            } else {
                sqlite3_finalize(updateQuery)
                showAlert(alertMsg: "Failed to Save Notes.")
            }
        } else {
            showAlert(alertMsg: "Failed to Save Notes.")
        }
    }
    
    // Edit button clicked
    @IBAction func btnEdit_click(_ sender: UIButton) {
        performSegue(withIdentifier: "EditDetailSegue", sender: self)
    }
    
    // prepare function
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if (segue.identifier == "EditDetailSegue"){
            let EditDetailsVC = segue.destination as! EditDetailsViewController
            
            EditDetailsVC.editDetailID = clientDetailID
            EditDetailsVC.editDetailFName = clientDetailFName
            EditDetailsVC.editDetailLName = clientDetailLName
            EditDetailsVC.editDetailEmail = clientDetailEmail
            EditDetailsVC.editDetailAddress = clientDetailAddress
            EditDetailsVC.editDetailPhone = clientDetailPhone
            EditDetailsVC.editDetailNotes = clientDetailNotes
        }
    }
    
    // Delete button clicked
    @IBAction func btnDelete_click(_ sender: UIButton) {
        let controller = UIAlertController(title: "Delete Contact?", message: "Are you sure you wish to delete contact?", preferredStyle: .alert)
        
        // Yes button, if clicked delete currently selected contact from db
        let btnYes = UIAlertAction(title: "Yes", style: .destructive) {_ in
            let db = self.openDatabase()
            self.delete(ContactID: self.clientDetailID, db: db)
            
            // Send notification to userViewController to reload new data
            NotificationCenter.default.post(name: NSNotification.Name("ContactUpdated"), object: nil)
        }
        
        let btnNo = UIAlertAction(title: "No", style: .cancel)
        
        controller.addAction(btnYes)
        controller.addAction(btnNo)
        
        self.present(controller, animated: true)
    }
    
    // Delete function
    func delete(ContactID: Int, db: OpaquePointer?) {
        let deleteSQL = "DELETE FROM Contacts WHERE ContactID = ?"
        var deleteMsg = ""
        var deleteSuccess = false
        var deleteQuery: OpaquePointer? = nil
        
        if (sqlite3_prepare_v2(db, deleteSQL, -1, &deleteQuery, nil) == SQLITE_OK) {
            
            sqlite3_bind_int(deleteQuery, 1, Int32(ContactID))
            
            if (sqlite3_step(deleteQuery) == SQLITE_DONE) {
                print("Delete Success")
                deleteMsg = "Delete Successful"
                deleteSuccess = true
            } else {
                print("Delete Failed")
                deleteMsg = "Delete Failed"
            }
        } else {
            print("Delete prepare statement failed.")
        }
        
        sqlite3_finalize(deleteQuery)
        
        let controller = UIAlertController(title: "Delete", message: deleteMsg, preferredStyle: .alert)
        
        // Ok button, dismiss segue after tapping ok
        let btnOk = UIAlertAction(title: "Ok", style: .default) { _ in
            if (deleteSuccess == true) {
                self.dismiss(animated: true) {
                    self.navigationController?.popViewController(animated: true)
                }
            }
        }
        
        controller.addAction(btnOk)
        
        self.present(controller, animated: true)
        
    }
    
    // Show alert function
    func showAlert(alertMsg: String) {
        let alert = UIAlertController(title: "Errors", message: alertMsg, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        self.present(alert, animated: true)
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
}
