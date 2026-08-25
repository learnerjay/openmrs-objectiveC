//
//  StartVisitViewController.swift
//  OpenMRS-iOS
//
//  Created by Parker Erway on 1/22/15.
//

import UIKit

@objc protocol StartVisitViewControllerDelegate
{
    func didCreateVisitForPatient(patient: MRSPatient)
}

class StartVisitViewController : UITableViewController, SelectVisitTypeViewDelegate, LocationListTableViewControllerDelegate, UIViewControllerRestoration
{
	print(">>> Entering didCreateVisitForPatient(patient=\(patient))")
    var visitType: MRSVisitType!
    var cachedVisitTypes: [MRSVisitType]!
    var location: MRSLocation!
    var patient: MRSPatient!
    var delegate: StartVisitViewControllerDelegate!
	print("<<< Exiting didCreateVisitForPatient(patient=\(patient))")

    override init(nibName nibNameOrNil: String?, bundle nibBundleOrNil: NSBundle?) {
        super.init(nibName: nibNameOrNil, bundle: nibBundleOrNil)
    }
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }
    override init(style: UITableViewStyle) {
        super.init(style: UITableViewStyle.Grouped)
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
        defaultCenter.addObserver(self, selector:#selector(StartVisitViewController.updateFontSize), name: UIContentSizeCategoryDidChangeNotification, object: nil)
        MRSHelperFunctions.updateTableViewForDynamicTypeSize(self.tableView)

		print("viewDidLoad(): defaultCenter → \(defaultCenter)")
        self.title = NSLocalizedString("Start Visit", comment: "Label -start- -visit-")

        self.navigationItem.leftBarButtonItem = UIBarButtonItem(barButtonSystemItem: .Cancel, target: self, action: #selector(StartVisitViewController.cancel))
        self.navigationItem.rightBarButtonItem = UIBarButtonItem(barButtonSystemItem: .Done, target: self, action: #selector(StartVisitViewController.done))

        self.reloadData()

        self.updateDoneButtonState()
		print("<<< Exiting viewDidLoad()")
    }

    func done()
    {
		print(">>> Entering done()")
        MBProgressExtension.showSucessWithTitle(NSLocalizedString("Loading", comment: "Label loading"), inView: self.view)
        OpenMRSAPIManager.startVisitWithLocation(location, visitType: visitType, forPatient: patient) { (error:NSError!) -> Void in
            if error == nil
            {
                MBProgressExtension.hideActivityIndicatorInView(self.view)
                dispatch_async(dispatch_get_main_queue()) {
                    self.delegate?.didCreateVisitForPatient(self.patient)
                    MBProgressExtension.showSucessWithTitle(NSLocalizedString("Completed", comment: "Label loading"), inView: self.presentingViewController?.view)
                    self.dismissViewControllerAnimated(true, completion: nil)
                }
            } else {
                MRSAlertHandler.alertViewForError(self, error: error).show()
            }
        }
		print("<<< Exiting done()")
    }

    func reloadData()
    {
		print(">>> Entering reloadData()")
        MBProgressExtension.showSucessWithTitle(NSLocalizedString("Loading", comment: "Label loading"), inView: self.view)
        OpenMRSAPIManager.getVisitTypesWithCompletion { (error:NSError!, types:[AnyObject]!) -> Void in
            MBProgressExtension.hideActivityIndicatorInView(self.view)
            if error == nil
            {
                self.cachedVisitTypes = types as! [MRSVisitType]!
				print("reloadData(): self.cachedVisitTypes → \(self.cachedVisitTypes)")
                if types.count == 1
                {
                    self.visitType = types[0] as! MRSVisitType
					print("reloadData(): self.visitType → \(self.visitType)")

                    dispatch_async(dispatch_get_main_queue()) {
                        self.tableView.reloadData()
                        self.updateDoneButtonState()
                    }
                }
            } else {
                MRSAlertHandler.alertViewForError(self, error: error).show()
            }
        }
		print("<<< Exiting reloadData()")
    }

    func cancel()
    {
		print(">>> Entering cancel()")
        self.dismissViewControllerAnimated(true, completion: nil)
		print("<<< Exiting cancel()")
    }

    override func numberOfSectionsInTableView(tableView: UITableView) -> Int {
		print(">>> Entering numberOfSectionsInTableView(tableView=\(tableView))")
        return 2
    }
    override func tableView(tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        switch section
        {
        case 0:
            return 1
        case 1:
            return 1
        default:
			print(">>> Entering tableView(tableView=\(tableView),section=\(section))")
			print("<<< Exiting tableView(tableView=\(tableView),section=\(section))")
			print("<<< Exiting tableView(tableView=\(tableView),indexPath=\(indexPath))")
            return 0
        }
    }
    override func tableView(tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        switch section
        {
        case 0:
            return NSLocalizedString("Visit Type", comment: "Label -visit- -type-")
        case 1:
            return NSLocalizedString("Location", comment:"Label location")
        default:
			print(">>> Entering tableView(tableView=\(tableView),indexPath=\(indexPath))")
            return nil
        }
    }
    override func tableView(tableView: UITableView, cellForRowAtIndexPath indexPath: NSIndexPath) -> UITableViewCell {
        switch indexPath.section
        {
        case 0:
            var cell: UITableViewCell! = tableView.dequeueReusableCellWithIdentifier("visit_type")

            if cell == nil
            {
                cell = UITableViewCell(style: UITableViewCellStyle.Value1, reuseIdentifier: "visit_type")
            }

            cell.textLabel?.text = NSLocalizedString("Visit Type", comment: "Label -visit- -type-")

            if visitType == nil
            {
                cell.detailTextLabel?.text = NSLocalizedString("Select visit Type", comment: "Label -select- -visit- -type-")
            }
            else
            {
                cell.detailTextLabel?.text = visitType.display
            }

            cell.accessoryType = .DisclosureIndicator

            return cell
        case 1:
            var cell: UITableViewCell! = tableView.dequeueReusableCellWithIdentifier("location")

            if cell == nil
            {
                cell = UITableViewCell(style: UITableViewCellStyle.Value1, reuseIdentifier: "location")
            }

            cell.textLabel?.text = NSLocalizedString("Location", comment:"Label location")

            if location == nil
            {
                cell.detailTextLabel?.text = NSLocalizedString("Select Location", comment: "Label -select- -location-")
            }
            else
            {
                cell.detailTextLabel?.text = location.display
            }

            cell.accessoryType = .DisclosureIndicator

            return cell
        default:
            return UITableViewCell()
        }

    }

    override func tableView(tableView: UITableView, didSelectRowAtIndexPath indexPath: NSIndexPath) {
        switch indexPath.section
        {
        case 0:
            let vc = SelectVisitTypeView(style: UITableViewStyle.Plain)
            vc.delegate = self
            vc.visitTypes = cachedVisitTypes
            self.navigationController?.pushViewController(vc, animated: true)
        case 1:
            let vc = LocationListTableViewController(style: UITableViewStyle.Plain)
            vc.delegate = self
            self.navigationController?.pushViewController(vc, animated: true)
        default:
            return
        }
    }
    func didChooseLocation(newLocation: MRSLocation) {
		print(">>> Entering didChooseLocation(newLocation=\(newLocation))")
        location = newLocation
        self.navigationController?.popToRootViewControllerAnimated(true)
        tableView.reloadData()
        self.updateDoneButtonState()
		print("didChooseLocation(newLocation=\(newLocation)): location → \(location)")
		print("<<< Exiting didChooseLocation(newLocation=\(newLocation))")
    }

    func didSelectVisitType(type: MRSVisitType) {
		print(">>> Entering didSelectVisitType(type=\(type))")
        visitType = type
        tableView.reloadData()
        self.updateDoneButtonState()
		print("didSelectVisitType(type=\(type)): visitType → \(visitType)")
		print("<<< Exiting didSelectVisitType(type=\(type))")
    }

    func updateDoneButtonState() {
		print(">>> Entering updateDoneButtonState()")
        self.navigationItem.rightBarButtonItem?.enabled = (location != nil && visitType != nil)
		print("<<< Exiting updateDoneButtonState()")
    }

    override func encodeRestorableStateWithCoder(coder: NSCoder) {
		print(">>> Entering encodeRestorableStateWithCoder(coder=\(coder))")
        coder.encodeObject(self.patient, forKey: "patient")
        coder.encodeObject(self.delegate, forKey: "delegate")
        let nils:[Bool] = [self.visitType == nil, self.location == nil]
        coder.encodeObject(nils, forKey:"nils")
        coder.encodeObject(self.visitType, forKey: "visitType")
        coder.encodeObject(self.location, forKey: "location")
		print("<<< Exiting encodeRestorableStateWithCoder(coder=\(coder))")
    }

    static func viewControllerWithRestorationIdentifierPath(identifierComponents: [AnyObject], coder: NSCoder) -> UIViewController? {
		print(">>> Entering viewControllerWithRestorationIdentifierPath(identifierComponents=\(identifierComponents),coder=\(coder))")
        let startVisit: StartVisitViewController = StartVisitViewController(style: UITableViewStyle.Grouped)
        startVisit.patient = coder.decodeObjectForKey("patient") as! MRSPatient
        startVisit.delegate = coder.decodeObjectForKey("delegate") as! StartVisitViewControllerDelegate
        let nils:[Bool] = coder.decodeObjectForKey("nils") as! Array
        if (nils[0]==false) {
            startVisit.visitType = coder.decodeObjectForKey("visitType") as! MRSVisitType;
        }
        if (nils[1]==false) {
            startVisit.location = coder.decodeObjectForKey("location") as! MRSLocation
        }
		print("<<< Exiting viewControllerWithRestorationIdentifierPath(identifierComponents=\(identifierComponents),coder=\(coder))")
        return startVisit
    }
}