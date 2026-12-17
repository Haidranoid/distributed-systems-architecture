using PostsService.DTOs.Requests;
using PostsService.DTOs.Responses;
using PostsService.Mappers;
using PostsService.Models;
using PostsService.Repositories;

namespace PostsService.Services;

public class PostService : IPostService
{
    private readonly IPostRepository _repository;

    public PostService(IPostRepository repository)
    {
        _repository = repository;
    }

    public async Task<IEnumerable<PostResponse>> GetAllAsync()
    {
        var posts = await _repository.GetAllAsync();

        return PostMapper.ToPostResponse(posts);
    }

    public async Task<PostResponse?> GetByIdAsync(long id)
    {
        var post = await _repository.GetByIdAsync(id);

        if (post is null)
            return null;

        return PostMapper.ToPostResponse(post);
    }

    public async Task<PostResponse> CreateAsync(CreatePostRequest createPostRequest)
    {
        var postToCreate = new Post
        {
            Title = createPostRequest.Title,
            Content = createPostRequest.Content
        };

        await _repository.CreateAsync(postToCreate);

        return PostMapper.ToPostResponse(postToCreate);
    }

    public async Task<PostResponse?> UpdateAsync(long id, UpdatePostRequest updatePostRequest)
    {
        var postToUpdate = await _repository.GetByIdAsync(id);

        if (postToUpdate is null)
            return null;


        if (updatePostRequest.Title != "")
            postToUpdate.Title = updatePostRequest.Title;

        if (updatePostRequest.Content != "")
            postToUpdate.Content = updatePostRequest.Content;


        await _repository.UpdateAsync(postToUpdate);

        return PostMapper.ToPostResponse(postToUpdate);
    }

    public async Task<bool> DeleteAsync(long id)
    {
        var postToDelete = await _repository.GetByIdAsync(id);

        if (postToDelete is null)
            return false;

        await _repository.DeleteAsync(postToDelete);

        return true;
    }
}