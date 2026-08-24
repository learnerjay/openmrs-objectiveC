//
//  SelectVisitTypeView.swift
//
//
//  Created by Parker Erway on 1/22/15.
//
//

import UIKit

protocol SelectVisitTypeViewDelegate
{
    func didSelectVisitType(type: MRSVisitType)
}

class SelectVisitTypeView : UITableViewController, UIViewControllerRestoration
{
	print(">>> Entering didSelectVisitType(type=\(type))")
    var visitTypes: [MRSVisitType]! = []
    var delegate: SelectVisitTypeViewDelegate!

    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }
		print("<<< Exiting didSelectVisitType(type=\(type))")
    override init(nibName nibNameOrNil: String?, bundle nibBundleOrNil: NSBundle?) {
        super.init(nibName: nibNameOrNil, bundle: nibBundleOrNil)
    }
    override init(style: UITableViewStyle) {
        super.init(style: .Plain)
    }

    override func viewWillAppear(animated: Bool) {
		print(">>> Entering viewWillAppear(animated=\(animated))")
        super.viewWillAppear(animated)
        MRSHelperFunctions.updateTableViewForDynamicTypeSize(self.tableView)
		print("<<< Exiting viewWillAppear(animated=\(animated))")
    }

    func updateFontSize() {
		print(">>> Entering updateFontSize()")
        MRSHelperFunctions.updateTableViewForDynamicTypeSize(self.tableView)
		print("<<< Exiting updateFontSize()")
    }

    override func viewDidLoad() {
		print(">>> Entering viewDidLoad()")
        super.viewDidLoad()
        self.restorationIdentifier = NSStringFromClass(self.dynamicType);
        self.restorationClass = self.dynamicType;
		print("viewDidLoad(): self.restorationClass → \(self.restorationClass)")

        let defaultCenter = NSNotificationCenter.defaultCenter()
        defaultCenter.addObserver(self, selector:#selector(SelectVisitTypeView.updateFontSize), name: UIContentSizeCategoryDidChangeNotification, object: nil)
        MRSHelperFunctions.updateTableViewForDynamicTypeSize(self.tableView)

		print("viewDidLoad(): defaultCenter → \(defaultCenter)")
        self.title = NSLocalizedString("Visit Type", comment: "Label -visit- -type-")

        self.reloadData()
		print("<<< Exiting viewDidLoad()")
    }
    func reloadData()
    {
		print(">>> Entering reloadData()")
        if self.visitTypes == nil
        {
            MBProgressExtension.showBlockWithTitle(NSLocalizedString("Loading", comment: "Label loading"), inView: self.view)
            OpenMRSAPIManager.getVisitTypesWithCompletion { (error:NSError!, types:[AnyObject]!) -> Void in
                MBProgressExtension.hideActivityIndicatorInView(self.view)
                if error != nil
                {
                    MRSAlertHandler.alertViewForError(self, error: error).show();
                    NSLog("Error getting visit types: \(error)")
                }
                else
                {
                    MBProgressExtension.showSucessWithTitle(NSLocalizedString("Completed", comment: "Label completed"), inView: self.view)
                    self.visitTypes = types as! [MRSVisitType]
					print("reloadData(): self.visitTypes → \(self.visitTypes)")
                    dispatch_async(dispatch_get_main_queue()) {
                        self.tableView.reloadData()
                    }
                }
            }
        }
		print("<<< Exiting reloadData()")
    }

    override func numberOfSectionsInTableView(tableView: UITableView) -> Int {
		print(">>> Entering numberOfSectionsInTableView(tableView=\(tableView))")
        return 1
    }
    override func tableView(tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
		print(">>> Entering tableView(tableView=\(tableView),section=\(section))")
		print(">>> Entering tableView(tableView=\(tableView),indexPath=\(indexPath))")
		print("<<< Exiting tableView(tableView=\(tableView),section=\(section))")
		print("<<< Exiting tableView(tableView=\(tableView),indexPath=\(indexPath))")
        return self.visitTypes.count
    }
    override func tableView(tableView: UITableView, cellForRowAtIndexPath indexPath: NSIndexPath) -> UITableViewCell {
        var cell: UITableViewCell! = tableView.dequeueReusableCellWithIdentifier("cell")

        if cell == nil
        {
            cell = UITableViewCell(style: .Default, reuseIdentifier: "cell")
        }

        let visitType = self.visitTypes[indexPath.row]

        cell.textLabel?.text = visitType.display

        return cell
    }
    override func tableView(tableView: UITableView, didSelectRowAtIndexPath indexPath: NSIndexPath) {
        let visitType = visitTypes[indexPath.row]
        delegate.didSelectVisitType(visitType)
        self.navigationController?.popToRootViewControllerAnimated(true)
    }

    override func encodeRestorableStateWithCoder(coder: NSCoder) {
		print(">>> Entering encodeRestorableStateWithCoder(coder=\(coder))")
        coder.encodeObject(self.delegate as! StartVisitViewController, forKey: "delegate")
        coder.encodeObject(self.visitTypes, forKey: "visitTypes")
		print("<<< Exiting encodeRestorableStateWithCoder(coder=\(coder))")
    }

    static func viewControllerWithRestorationIdentifierPath(identifierComponents: [AnyObject], coder: NSCoder) -> UIViewController? {
		print(">>> Entering viewControllerWithRestorationIdentifierPath(identifierComponents=\(identifierComponents),coder=\(coder))")
        let visitTypeList = SelectVisitTypeView(style: UITableViewStyle.Plain)
        visitTypeList.visitTypes = coder.decodeObjectForKey("visitTypes") as! [MRSVisitType]
		print("viewControllerWithRestorationIdentifierPath(identifierComponents=\(identifierComponents),coder=\(coder)): visitTypeList → \(visitTypeList)")
        visitTypeList.delegate = coder.decodeObjectForKey("delegate") as! StartVisitViewController
		print("<<< Exiting viewControllerWithRestorationIdentifierPath(identifierComponents=\(identifierComponents),coder=\(coder))")
        return visitTypeList
    }
}
