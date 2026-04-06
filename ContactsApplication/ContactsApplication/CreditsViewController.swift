//
//  CreditsViewController.swift
//  ContactsApplication
//
//  Created by Jordan Boucher on 2026-03-23.
//

import UIKit

class CreditsViewController: UIViewController {

    @IBOutlet weak var lblDate: UILabel!
    override func viewDidLoad() {
        super.viewDidLoad()
        
        let currentDate = Date()
        let formatter = DateFormatter()
        formatter.dateFormat = "MM-dd-yyyy"
        lblDate.text = formatter.string(from: currentDate)
    }

}
