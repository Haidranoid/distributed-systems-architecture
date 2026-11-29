using PostsService.DTOs.Responses;
using PostsService.Models;

namespace PostsService.Mappers;

public static class PostMapper
{
    public static PostResponse ToPostResponse(Post post)
    {
        return new PostResponse
        {
            Id = post.Id,
            Title = post.Title,
            Content = post.Content
        };
    }

    public static IEnumerable<PostResponse> ToPostResponse(IEnumerable<Post> posts)
    {
        return posts.Select(ToPostResponse);
    }
}