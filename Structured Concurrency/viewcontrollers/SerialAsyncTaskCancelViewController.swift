//
//  ConcurrentTaskCancelViewController.swift
//  Structured Concurrency
//
//  Created by Imho Jang on 9/1/25.
//

import UIKit

class AsyncSyncTaskCancelViewController: UIViewController {

    private let stackView = UIStackView()
    private var imageViews = [UIImageView]()
    
    private var imageLoadTask: Task<Void, Never>?
    
    func loadImage() async throws -> UIImage? {
        print("--------")
        print("작업 시작!")
        guard !Task.isCancelled else {
            print("작업 취소가 감지되어 중단합니다.")
            return nil
        }
        print("작업 중 ...")
        let (data, _) = try await URLSession.shared.data(from: imageUrl)
        print("작업 완료")
        print("--------")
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
        for _ in 0..<5 {
            let imageView = UIImageView()
            imageView.layer.borderColor = UIColor.black.cgColor
            imageView.layer.borderWidth = 1
            imageView.contentMode = .scaleAspectFit
            imageViews.append(imageView)
        }
    }
    
    private func loadImages() {
        imageLoadTask = Task {
            for imageView in imageViews {
                imageView.image = try? await loadImage()
            }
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

