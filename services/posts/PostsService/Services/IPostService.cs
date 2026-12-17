using PostsService.DTOs.Requests;
using PostsService.DTOs.Responses;

namespace PostsService.Services;

public interface IPostService
{
    Task<IEnumerable<PostResponse>> GetAllAsync();
    Task<PostResponse?> GetByIdAsync(long id);
    Task<PostResponse> CreateAsync(CreatePostRequest createPostRequest);
    Task<PostResponse?> UpdateAsync(long id, UpdatePostRequest updatePostRequest);
    Task<bool> DeleteAsync(long id);
}