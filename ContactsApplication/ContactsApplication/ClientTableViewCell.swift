//
//  ClientTableViewCell.swift
//  ContactsApplication
//
//  Created by Jordan Boucher on 2026-03-24.
//

import UIKit

class ClientTableViewCell: UITableViewCell {

    @IBOutlet weak var lblFullName: UILabel!
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }

}
