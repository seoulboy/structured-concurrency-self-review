//
//  MainViewController.swift
//  Structured Concurrency
//
//  Created by Imho Jang on 9/1/25.
//

import UIKit

final class MainViewController: UIViewController {
    
    private let stackView = UIStackView()
    private var buttons = [UIButton]()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .white
        setupView()
        appendButtons()
        buttons.forEach { stackView.addArrangedSubview($0) }
        stackView.addArrangedSubview(UIView())
    }
    
    private func setupView() {
        stackView.axis = .vertical
        stackView.distribution = .fill
        stackView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(stackView)
        
        NSLayoutConstraint.activate([
            stackView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            stackView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            stackView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            stackView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
        ])
    }
    
    private func appendButtons() {
        let serialAsyncButton = UIButton(type: .system)
        serialAsyncButton.setTitle("Serial Async", for: .normal)
        serialAsyncButton.addAction(
            UIAction { [weak self] _ in
                self?.navigationController?.pushViewController(SerialAsyncCallViewController(), animated: true)
            },
            for: .touchUpInside
        )
        buttons.append(serialAsyncButton)
        
        let concurrentAsyncButton = UIButton(type: .system)
        concurrentAsyncButton.setTitle("Concurrent Task", for: .normal)
        concurrentAsyncButton.addAction(
            UIAction { [weak self] _ in
                self?.navigationController?.pushViewController(ConcurrentTaskViewController(), animated: true)
            },
            for: .touchUpInside
        )
        buttons.append(concurrentAsyncButton)
        
        let concurrentAsyncCancelButton = UIButton(type: .system)
        concurrentAsyncCancelButton.setTitle("Concurrent Task Cancel", for: .normal)
        concurrentAsyncCancelButton.addAction(
            UIAction { [weak self] _ in
                self?.navigationController?.pushViewController(AsyncSyncTaskCancelViewController(), animated: true)
            },
            for: .touchUpInside
        )
        buttons.append(concurrentAsyncCancelButton)

        let asyncLetButton = UIButton(type: .system)
        asyncLetButton.setTitle("Async Let", for: .normal)
        asyncLetButton.addAction(
            UIAction { [weak self] _ in
                self?.navigationController?.pushViewController(AsyncLetViewController(), animated: true)
            },
            for: .touchUpInside
        )
        buttons.append(asyncLetButton)

        let taskGroupShowAllAtOnceButton = UIButton(type: .system)
        taskGroupShowAllAtOnceButton.setTitle("TaskGroupShowAllAtOnce", for: .normal)
        taskGroupShowAllAtOnceButton.addAction(
            UIAction { [weak self] _ in
                self?.navigationController?.pushViewController(TaskGroupShowAllAtOnceViewController(), animated: true)
            },
            for: .touchUpInside
        )
        buttons.append(taskGroupShowAllAtOnceButton)
        
        let taskGroupShowOnLoadButton = UIButton(type: .system)
        taskGroupShowOnLoadButton.setTitle("TaskGroupShowOnLoad", for: .normal)
        taskGroupShowOnLoadButton.addAction(
            UIAction { [weak self] _ in
                self?.navigationController?.pushViewController(TaskGroupShowOnLoadViewController(), animated: true)
            },
            for: .touchUpInside
        )
        buttons.append(taskGroupShowOnLoadButton)
        
        let allTypesButton = UIButton(type: .system)
        allTypesButton.setTitle("All Types", for: .normal)
        allTypesButton.addAction(
            UIAction { [weak self] _ in
                self?.navigationController?.pushViewController(AllTypesOfAsyncViewController(), animated: true)
            },
            for: .touchUpInside
        )
        buttons.append(allTypesButton)
    }
}
