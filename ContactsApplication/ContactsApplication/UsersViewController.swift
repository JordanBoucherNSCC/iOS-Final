//
//  UsersViewController.swift
//  ContactsApplication
//
//  Created by Jordan Boucher on 2026-03-23.
//

import UIKit
import SQLite3
import Foundation

class UsersViewController: UIViewController, UITableViewDelegate, UITableViewDataSource {

    @IBOutlet weak var clientTable: UITableView!
    
    var contactList: [contact] = []
    
    var selectedContact: Int = 0;
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        clientTable.dataSource = self
        clientTable.delegate = self
        
        if let db = openDatabase() {
            contactList = readDB(db: db)
            
        }
        
        // Call reload contacts function when notification is received from segue's
        NotificationCenter.default.addObserver(self, selector: #selector(reloadContacts), name: NSNotification.Name("ContactUpdated"), object: nil)
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        if let db = openDatabase() {
            contactList = readDB(db: db)
            contactList.sort { $0.LastName < $1.LastName }
            clientTable.reloadData()
        }
    }
    
    // Function to reload contacts
    @objc func reloadContacts() {
        if let db = openDatabase() {
            contactList = readDB(db: db)
            contactList.sort { $0.LastName < $1.LastName }
            clientTable.reloadData()
        }
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return contactList.count;
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let contactCell = tableView.dequeueReusableCell(withIdentifier: "ContactCell", for: indexPath) as! ClientTableViewCell
        
        let person = contactList[indexPath.row]
        contactCell.lblFullName.text = "\(person.LastName), \(person.FirstName)"
        return contactCell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        selectedContact = indexPath.row;
        performSegue(withIdentifier: "ClientDetailSegue", sender: self)
        
    }
    
    // Prepare function
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if (segue.identifier == "ClientDetailSegue"){
            let clientDetailVC = segue.destination as! ClientDetailViewController
            let selected = contactList[selectedContact]
            
            clientDetailVC.clientDetailID = selected.ContactID
            clientDetailVC.clientDetailFName = selected.FirstName
            clientDetailVC.clientDetailLName = selected.LastName
            clientDetailVC.clientDetailEmail = selected.Email
            clientDetailVC.clientDetailAddress = selected.Address
            clientDetailVC.clientDetailPhone = selected.Phone
            clientDetailVC.clientDetailNotes = selected.Notes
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
            return db
        }
    }
    
    // Function to read data from database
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
