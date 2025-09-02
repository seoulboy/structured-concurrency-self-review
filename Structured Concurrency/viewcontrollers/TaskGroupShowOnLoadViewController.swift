//
//  TaskGroupShowOnLoadViewController.swift
//  Structured Concurrency
//
//  Created by Imho Jang on 9/1/25.
//

import UIKit

class TaskGroupShowOnLoadViewController: UIViewController {

    private let stackView = UIStackView()
    private var imageViews = [UIImageView]()
    
    private var imageLoadTask: Task<Void, Error>?
    
    func loadImage() async throws -> UIImage? {
        let (data, _) = try await URLSession.shared.data(from: imageUrl)
        return UIImage(data: data)
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .white
        appendImageViews()
        setupView()
        loadImages()
        addCancelButtonToStackView()
    }
    
    private func appendImageViews() {
        for _ in 0..<6 {
            let imageView = UIImageView()
            imageView.layer.borderColor = UIColor.black.cgColor
            imageView.layer.borderWidth = 1
            imageView.contentMode = .scaleAspectFit
            imageViews.append(imageView)
        }
    }
    
    private func loadImages() {
        imageLoadTask = Task {
            
            await withTaskGroup(of: (Int, UIImage?).self, body: { group in
                for i in 0..<imageViews.count {
                    group.addTask { [weak self] in
                        return (i, try? await self?.loadImage())
                    }
                }
                
                for await (i, image) in group {
                    await MainActor.run {
                        print(image)
                        imageViews[i].image = image
                    }
                }
            })
        }
    }
    

    private func setupView() {
        stackView.axis = .vertical
        stackView.distribution = .fillEqually
        stackView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(stackView)
        
        imageViews.forEach { stackView.addArrangedSubview($0) }
        
        NSLayoutConstraint.activate([
            stackView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            stackView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            stackView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            stackView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor)
        ])
    }
    
    private func addCancelButtonToStackView() {
        let cancelButton = UIButton(type: .system)
        cancelButton.setTitle("Cancel Tasks", for: .normal)
        cancelButton.addAction(
            UIAction { [weak self] _ in
                self?.imageLoadTask?.cancel()
            },
            for: .touchUpInside
        )
        
        stackView.addArrangedSubview(cancelButton)
    }
}


